mod linux;
mod policy;

use linux::{Device, Link};
use policy::{Sample, Stats, WINDOW};
use std::collections::BTreeMap;
use std::fmt::Write;
use std::fs;
use std::io;
use std::path::Path;
use std::process::ExitCode;
use std::time::{Duration, Instant};

struct Pad {
    device: Device,
    sample: Sample,
    stats: Option<Stats>,
    tried: bool,
}

struct Adjustment {
    target: usize,
    link: Link,
    baseline: Vec<Stats>,
    verified: bool,
}

struct Adapter {
    pads: Vec<Pad>,
    started: Instant,
    adjustment: Option<Adjustment>,
}

impl Adapter {
    fn new() -> Self {
        Self {
            pads: Vec::new(),
            started: Instant::now(),
            adjustment: None,
        }
    }

    fn reset(&mut self, reason: &str) {
        if let Some(a) = self.adjustment.take() {
            eprintln!(
                "{}: restoring default timing ({reason})",
                self.pads[a.target].device.name
            );
        }
        self.started = Instant::now();
        for pad in &mut self.pads {
            pad.sample = Sample::default();
            pad.stats = None;
        }
    }

    fn membership_changed(&mut self) {
        self.reset("controller set changed");
        for pad in &mut self.pads {
            pad.tried = false;
        }
    }

    fn tick(&mut self, now: Instant) {
        if let Some(a) = &mut self.adjustment {
            let stalled = self.pads.iter().zip(&a.baseline).any(|(p, s)| {
                s.streaming()
                    && now.duration_since(p.sample.last.unwrap_or(self.started))
                        >= Duration::from_millis(500)
            });
            if stalled {
                self.reset("report timeout");
                return;
            }
            if !a.link.maintain() {
                self.reset("timing request rejected or unstable");
                return;
            }
        }
        let elapsed = now.duration_since(self.started);
        if elapsed < WINDOW {
            return;
        }
        self.started = now;
        let stats: Vec<_> = self
            .pads
            .iter_mut()
            .map(|p| {
                let stats = p.sample.finish(elapsed);
                p.stats = Some(stats);
                stats
            })
            .collect();

        if let Some(a) = &mut self.adjustment {
            if !policy::improved(&a.baseline, &stats, a.target) {
                self.reset("no sustained improvement");
            } else if !a.verified {
                a.verified = true;
                eprintln!(
                    "{}: keeping 12.5 ms timing; P95 gaps (ms) {:?} -> {:?}",
                    self.pads[a.target].device.name,
                    a.baseline.iter().map(|s| s.p95).collect::<Vec<_>>(),
                    stats.iter().map(|s| s.p95).collect::<Vec<_>>()
                );
            }
            return;
        }

        // One change at a time, and at most one trial per sender until the
        // set of controllers on this adapter changes.
        for i in policy::candidates(&stats) {
            let pad = &mut self.pads[i];
            if pad.tried {
                continue;
            }
            pad.tried = true;
            if let Some(link) = Link::start(&pad.device) {
                eprintln!(
                    "{}: testing 12.5 ms timing at {} Hz",
                    pad.device.name, stats[i].hz
                );
                self.adjustment = Some(Adjustment {
                    target: i,
                    link,
                    baseline: stats,
                    verified: false,
                });
                break;
            }
            eprintln!(
                "{}: Classic timing unavailable; monitoring only",
                pad.device.name
            );
        }
    }

    fn status(&self, output: &mut String, number: usize) {
        let scheduling = match &self.adjustment {
            Some(a) if a.verified => "Balanced",
            Some(_) => "Testing",
            None => "Default",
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
            let adjustment = self.adjustment.as_ref().filter(|a| a.target == i);
            let state = if !s.streaming() {
                "Sparse"
            } else if s.degraded() {
                "Degraded"
            } else if let Some(a) = adjustment {
                if a.verified { "Adjusted" } else { "Testing" }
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
                tried: false,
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
                    Ok(true) => pad.sample.report(now),
                    Ok(false) => (),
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
