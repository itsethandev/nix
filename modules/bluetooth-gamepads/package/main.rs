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
    busy: bool,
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
    review_at: Instant,
    probe: Option<Step>,
}

impl Adapter {
    fn new() -> Self {
        Self {
            pads: Vec::new(),
            started: Instant::now(),
            changes: Vec::new(),
            review_at: Instant::now(),
            probe: None,
        }
    }

    fn revert(&mut self, keep: usize, reason: &str) {
        self.probe = None;
        for a in self.changes.drain(keep..).rev() {
            let pad = &mut self.pads[a.step.target];
            eprintln!("{}: ending adjustment ({reason})", pad.device.name);
            pad.retry_at = Instant::now() + Duration::from_secs(120);
        }
        self.started = Instant::now();
        for pad in &mut self.pads {
            pad.sample = Sample::default();
            pad.stats = None;
            pad.busy = false;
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
        if self.probe.is_some() && elapsed >= Duration::from_secs(1) {
            self.check_defaults(elapsed);
            return;
        }
        if elapsed < WINDOW {
            return;
        }
        self.started = now;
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

        if let Some(a) = self.changes.last_mut() {
            if !a.timing.confirmed() {
                return;
            }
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
                    self.review_at = now + Duration::from_secs(600);
                    return;
                }
                Decision::Observe => return,
                Decision::Explore => (),
            }
            // Only release the most recent change. A short probe avoids
            // spending two full baseline windows with a known bad schedule.
            if now >= self.review_at {
                let adjustment = self.changes.pop().unwrap();
                self.probe = Some(adjustment.step);
                drop(adjustment.timing);
                self.started = Instant::now();
                for pad in &mut self.pads {
                    pad.sample = Sample::default();
                }
                return;
            }
        }
        self.try_next(stats, now);
    }

    fn check_defaults(&mut self, elapsed: Duration) {
        let step = self.probe.take().unwrap();
        let needed = self
            .pads
            .iter_mut()
            .zip(&step.baseline)
            .any(|(pad, baseline)| {
                let current = pad.sample.finish(elapsed);
                baseline.degraded() && (!current.streaming() || current.degraded())
            });
        if needed {
            self.start_trial(step);
        } else {
            eprintln!("Default timing passed the recheck; leaving link active");
        }
        self.started = Instant::now();
        self.review_at = self.started + Duration::from_secs(600);
        for p in &mut self.pads {
            p.sample = Sample::default();
            p.busy = false;
        }
    }

    fn start_trial(&mut self, step: Step) {
        let device = &self.pads[step.target].device;
        let timing = Timing::start(device.classic.clone().unwrap(), device.name.clone());
        self.changes.push(Adjustment { timing, step });
    }

    fn try_next(&mut self, stats: Vec<Stats>, now: Instant) {
        let targets = policy::candidates(&stats);
        let candidate = targets.iter().copied().find(|&i| {
            let pad = &self.pads[i];
            pad.busy
                && pad.retry_at <= now
                && pad.device.classic.is_some()
                && !self.changes.iter().any(|a| a.step.target == i)
        });
        for (i, pad) in self.pads.iter_mut().enumerate() {
            pad.busy = candidate.is_none() && targets.contains(&i);
        }
        if let Some(i) = candidate {
            let device = &self.pads[i].device;
            eprintln!(
                "{}: testing 12.5 ms timing at {} Hz",
                device.name, stats[i].hz
            );
            self.start_trial(Step::new(i, stats));
        }
    }

    fn status(&self, output: &mut String, number: usize) {
        let scheduling = match self.changes.last() {
            _ if self.probe.is_some() => "Checking defaults",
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
                busy: false,
                streaming: false,
            });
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
    let mut adapters = Adapters::new();
    let mut next_scan = Instant::now();
    while linux::running_service() {
        if Instant::now() >= next_scan {
            discover(&mut adapters);
            publish(&adapters, dir)?;
            next_scan = Instant::now() + Duration::from_secs(2);
        }
        let devices: Vec<_> = adapters
            .values()
            .flat_map(|a| a.pads.iter().map(|p| &p.device))
            .collect();
        let mut events = linux::reports(&devices)?.into_iter();
        let now = Instant::now();
        for a in adapters.values_mut() {
            let mut gone = Vec::new();
            for (i, pad) in a.pads.iter_mut().enumerate() {
                match events.next().unwrap() {
                    Ok(Some(timestamp)) => pad.sample.report(timestamp, now),
                    Ok(None) => (),
                    Err(_) => gone.push(i),
                }
            }
            if !gone.is_empty() {
                a.membership_changed();
                for i in gone.into_iter().rev() {
                    a.pads.remove(i);
                }
            }
            a.tick(now);
        }
        adapters.retain(|_, a| !a.pads.is_empty());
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
