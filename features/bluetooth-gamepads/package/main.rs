mod linux;
mod policy;
mod timing;

use linux::Device;
use policy::{Decision, Sample, Stats, Step, WINDOW};
use std::collections::BTreeMap;
use std::fmt::Write;
use std::fs;
use std::io;
use std::path::Path;
use std::process::ExitCode;
use std::time::{Duration, Instant};
use timing::Timing;

struct Pad {
    device: Device,
    sample: Sample,
    stats: Option<Stats>,
    retry_at: Instant,
    uncertain: bool,
    streaming: bool,
}

struct Adjustment {
    step: Step,
    timing: Timing,
}

struct Adapter {
    pads: Vec<Pad>,
    started: Instant,
    changes: Vec<Adjustment>,
}

impl Adapter {
    fn new() -> Self {
        Self {
            pads: Vec::new(),
            started: Instant::now(),
            changes: Vec::new(),
        }
    }

    fn revert(&mut self, keep: usize, reason: &str) {
        while self.changes.len() > keep
            || (!self.changes.is_empty() && self.pads.iter().any(|p| p.uncertain))
        {
            let mut a = self.changes.pop().unwrap();
            let pad = &mut self.pads[a.step.target];
            pad.retry_at = Instant::now() + Duration::from_secs(120);
            pad.uncertain = !a.timing.finish();
            let outcome = if pad.uncertain {
                "trials suspended until disconnect"
            } else {
                "adjustment ended"
            };
            eprintln!("{}: {outcome} ({reason})", pad.device.name);
        }
        self.started = Instant::now();
        for pad in &mut self.pads {
            pad.sample = Sample::default();
            pad.stats = None;
        }
    }

    fn membership_changed(&mut self) {
        self.revert(0, "controller set changed");
        for pad in &mut self.pads {
            pad.retry_at = Instant::now();
        }
    }

    fn tick(&mut self, now: Instant) {
        if let Some(index) = self.changes.iter().position(|a| a.timing.failed()) {
            self.revert(index, "timing unavailable or unstable");
            return;
        }
        if let Some(a) = self.changes.last() {
            let stalled = self.pads.iter().zip(&a.step.baseline).any(|(p, s)| {
                s.streaming()
                    && now.duration_since(p.sample.last.unwrap_or(self.started))
                        >= Duration::from_millis(500)
            });
            if stalled {
                self.revert(self.changes.len() - 1, "report timeout");
                return;
            }
        }
        let elapsed = now.duration_since(self.started);
        if elapsed < WINDOW {
            return;
        }
        self.started = now;
        let previous: Vec<_> = self
            .pads
            .iter()
            .map(|p| p.stats.unwrap_or_default())
            .collect();
        let stats: Vec<_> = self
            .pads
            .iter_mut()
            .map(|p| {
                let stats = p.sample.finish(elapsed);
                p.streaming |= stats.streaming();
                p.stats = Some(stats);
                stats
            })
            .collect();

        if self.changes.iter().any(|a| !a.timing.confirmed())
            || self.pads.iter().any(|p| p.uncertain)
        {
            return;
        }
        if let Some(a) = self.changes.last_mut() {
            match a.step.evaluate(&stats) {
                Decision::Revert => {
                    self.revert(self.changes.len() - 1, "no sustained improvement");
                    return;
                }
                Decision::Keep => {
                    eprintln!(
                        "{}: verified 12.5 ms timing; P95 gaps (ms) {:?} -> {:?}",
                        self.pads[a.step.target].device.name,
                        a.step.baseline.iter().map(|s| s.p95).collect::<Vec<_>>(),
                        stats.iter().map(|s| s.p95).collect::<Vec<_>>()
                    );
                    return;
                }
                Decision::Observe => return,
                Decision::Explore => (),
            }
        }
        let candidate = policy::candidates(&previous, &stats)
            .into_iter()
            .find(|&i| {
                let pad = &self.pads[i];
                pad.retry_at <= now
                    && pad.device.monitored()
                    && !self.changes.iter().any(|a| a.step.target == i)
            });
        if let Some(i) = candidate {
            let device = &self.pads[i].device;
            eprintln!(
                "{}: testing 12.5 ms timing at {} Hz",
                device.name, stats[i].hz
            );
            self.changes.push(Adjustment {
                timing: Timing::start(device.peer.clone(), device.name.clone()),
                step: Step::new(i, stats),
            });
        }
    }

    fn status(&self, output: &mut String, number: usize) {
        let scheduling = match self.changes.last() {
            _ if self.pads.iter().any(|p| p.uncertain) => "Recovery unconfirmed",
            None => "Default",
            Some(_) if self.changes.iter().any(|a| !a.timing.confirmed()) => "Pending",
            Some(a) if !a.step.verified => "Testing",
            Some(_) => "Adjusted",
        };
        writeln!(
            output,
            "Adapter {number}   Controllers: {}   Scheduling: {scheduling}",
            self.pads.len()
        )
        .unwrap();
        writeln!(
            output,
            "{:30} {:>7} {:>8} {:>8} {:>8}   Status",
            "Controller", "Rate", "P50", "P95", "P99"
        )
        .unwrap();
        for (i, pad) in self.pads.iter().enumerate() {
            let name = &pad.device.name;
            if !pad.device.monitored() {
                writeln!(output, "{name:30}   Unmonitored").unwrap();
                continue;
            }
            let Some(s) = pad.stats else {
                writeln!(output, "{name:30}   Sampling...").unwrap();
                continue;
            };
            let adjustment = self.changes.iter().find(|a| a.step.target == i);
            let state = if !s.streaming() && pad.streaming {
                "Idle or stalled"
            } else if !s.streaming() {
                "Sparse"
            } else if adjustment.is_some_and(|a| !a.timing.confirmed()) {
                "Pending"
            } else if s.degraded() {
                "Degraded"
            } else if let Some(a) = adjustment {
                if a.step.verified {
                    "Adjusted"
                } else {
                    "Testing"
                }
            } else {
                "Normal"
            };
            writeln!(
                output,
                "{name:30} {:4} Hz {:5} ms {:5} ms {:5} ms   {state}",
                s.hz, s.p50, s.p95, s.p99
            )
            .unwrap();
        }
    }
}

type Adapters = BTreeMap<String, Adapter>;

fn discover(adapters: &mut Adapters) {
    for a in adapters.values_mut() {
        if a.pads.iter().any(|p| !p.device.path.exists()) {
            a.membership_changed();
            a.pads.retain(|p| p.device.path.exists());
        }
    }
    adapters.retain(|_, a| !a.pads.is_empty());
    for path in linux::devices() {
        if adapters
            .values()
            .flat_map(|a| &a.pads)
            .any(|p| p.device.path == path)
        {
            continue;
        }
        if let Some(device) = Device::open(path) {
            let a = adapters
                .entry(device.adapter.clone())
                .or_insert_with(Adapter::new);
            a.membership_changed();
            a.pads.push(Pad {
                device,
                sample: Sample::default(),
                stats: None,
                retry_at: Instant::now(),
                uncertain: false,
                streaming: false,
            });
        }
    }
    for a in adapters.values_mut() {
        let shared = a.pads.len() > 1;
        for pad in &mut a.pads {
            pad.device.monitor(shared);
        }
    }
}

fn publish(adapters: &Adapters, dir: &Path) -> io::Result<()> {
    let mut text = String::new();
    if adapters.is_empty() {
        text.push_str("No Bluetooth gamepads detected.\n");
    }
    for (i, a) in adapters.values().enumerate() {
        a.status(&mut text, i + 1);
    }
    let temp = dir.join("status.tmp");
    fs::write(&temp, text)?;
    fs::rename(temp, dir.join("status"))
}

fn daemon(dir: &Path) -> io::Result<()> {
    linux::install_shutdown_handler();
    let watch = linux::watch()?;
    let mut adapters = Adapters::new();
    let mut rescan = true;
    let mut next_scan = Instant::now();
    let mut next_status = Instant::now();
    while linux::running_service() {
        rescan |= Instant::now() >= next_scan;
        if rescan {
            discover(&mut adapters);
            next_scan = Instant::now() + Duration::from_secs(60);
        }
        if rescan || (Instant::now() >= next_status && adapters.values().any(|a| a.pads.len() > 1))
        {
            publish(&adapters, dir)?;
            next_status = Instant::now() + Duration::from_secs(2);
        }
        rescan = false;
        let devices: Vec<_> = adapters
            .values()
            .flat_map(|a| a.pads.iter().map(|p| &p.device))
            .collect();
        let mut events = linux::reports(&devices, watch, &mut rescan)?.into_iter();
        let now = Instant::now();
        for a in adapters.values_mut() {
            let mut failed = false;
            for pad in &mut a.pads {
                match events.next().unwrap() {
                    Ok(Some(timestamp)) => pad.sample.report(timestamp, now),
                    Ok(None) => (),
                    Err(_) => {
                        pad.device.monitor(false);
                        failed = true;
                    }
                }
            }
            if failed {
                rescan = true;
                a.revert(0, "report socket closed");
            }
            if !rescan && a.pads.len() > 1 {
                a.tick(now);
            }
        }
    }
    Ok(())
}

fn main() -> ExitCode {
    let result = match std::env::args().nth(1).as_deref() {
        Some("daemon") => match std::env::var_os("RUNTIME_DIRECTORY") {
            Some(dir) => daemon(Path::new(&dir)),
            None => Err(io::Error::other(
                "Start the bluetooth-gamepads systemd service",
            )),
        },
        Some("status") => fs::read_to_string("/run/bluetooth-gamepads/status")
            .map(|text| print!("{text}"))
            .map_err(|e| {
                io::Error::other(format!(
                    "Cannot read bluetooth-gamepads service status: {e}"
                ))
            }),
        _ => Err(io::Error::other("Usage: gamepadctl status")),
    };
    if let Err(e) = result {
        eprintln!("{e}");
        return ExitCode::FAILURE;
    }
    ExitCode::SUCCESS
}
