use std::time::{Duration, Instant};

pub const WINDOW: Duration = Duration::from_secs(10);

#[derive(Default)]
pub struct Sample {
    pub last: Option<Instant>,
    gaps: Vec<Duration>,
}

impl Sample {
    pub fn report(&mut self, now: Instant) {
        if let Some(last) = self.last.replace(now) {
            self.gaps.push(now - last);
        }
    }

    pub fn finish(&mut self, elapsed: Duration) -> Stats {
        self.gaps.sort_unstable();
        let n = self.gaps.len();
        let percentile = |p: usize| {
            if n == 0 {
                0
            } else {
                self.gaps[(n * p - 1) / 100].as_millis() as u64
            }
        };
        let stats = Stats {
            hz: (n as f64 / elapsed.as_secs_f64()).round() as u32,
            p50: percentile(50),
            p95: percentile(95),
            p99: percentile(99),
        };
        self.gaps.clear();
        stats
    }
}

#[derive(Clone, Copy, Debug, Default)]
pub struct Stats {
    pub hz: u32,
    pub p50: u64,
    pub p95: u64,
    pub p99: u64,
}

impl Stats {
    // Event-driven controllers can go silent between button presses.
    pub fn streaming(self) -> bool {
        self.hz >= 8 && self.p50 <= 80
    }

    pub fn degraded(self) -> bool {
        self.streaming() && (self.p95 >= 90 || self.p99 >= 150)
    }
}

pub fn candidates(stats: &[Stats]) -> Vec<usize> {
    let mut targets: Vec<_> = (0..stats.len())
        .filter(|&i| {
            stats[i].hz >= 100
                && stats
                    .iter()
                    .enumerate()
                    .any(|(j, s)| j != i && s.degraded() && stats[i].hz >= 2 * s.hz)
        })
        .collect();
    targets.sort_by_key(|&i| std::cmp::Reverse(stats[i].hz));
    targets
}

pub fn improved(before: &[Stats], after: &[Stats], target: usize) -> bool {
    // Allow the fast sender to slow down, but don't move the stalls to
    // another player. Require a substantial tail improvement for a victim.
    let mut helped = false;
    for (i, (old, new)) in before.iter().zip(after).enumerate() {
        if !old.streaming() {
            continue;
        }
        let minimum_rate = if i == target { 30 } else { old.hz * 3 / 4 };
        if !new.streaming()
            || new.hz < minimum_rate
            || new.p95 > (old.p95 + 20).max(70)
            || new.p99 > (old.p99 + 30).max(120)
        {
            return false;
        }
        if i != target
            && old.degraded()
            && new.hz >= old.hz
            && ((old.p95 >= 90 && new.p95 * 4 <= old.p95 * 3)
                || (old.p99 >= 150 && new.p99 * 4 <= old.p99 * 3))
        {
            helped = true;
        }
    }
    helped
}

#[cfg(test)]
mod tests {
    use super::*;

    const FAST: Stats = Stats {
        hz: 150,
        p50: 4,
        p95: 28,
        p99: 60,
    };
    const SLOW: Stats = Stats {
        hz: 15,
        p50: 30,
        p95: 210,
        p99: 270,
    };
    const OK: Stats = Stats {
        hz: 60,
        p50: 13,
        p95: 45,
        p99: 90,
    };

    #[test]
    fn windows_retain_the_boundary_interval() {
        let mut sample = Sample::default();
        let start = Instant::now();
        for i in 0..=100 {
            sample.report(start + Duration::from_millis(i * 10));
        }
        let first = sample.finish(Duration::from_secs(1));
        assert_eq!((first.hz, first.p95), (100, 10));
        sample.report(start + Duration::from_millis(1250));
        assert_eq!(sample.finish(WINDOW).p99, 250);
        assert!(!sample.finish(WINDOW).streaming());
    }

    #[test]
    fn needs_both_contention_and_a_busy_sender() {
        assert_eq!(candidates(&[FAST, SLOW, OK, FAST]), [0, 3]);
        assert!(candidates(&[FAST, OK, Stats::default()]).is_empty());
        assert!(candidates(&[FAST, Stats { hz: 2, ..SLOW }]).is_empty());
        assert!(candidates(&[SLOW]).is_empty());
    }

    #[test]
    fn protect_every_active_player() {
        let baseline = [FAST, SLOW, OK];
        assert!(improved(&baseline, &[OK, OK, OK], 0));
        assert!(!improved(&baseline, &baseline, 0));
        assert!(!improved(&baseline, &[OK, OK, SLOW], 0));
        assert!(!improved(&baseline, &[Stats::default(), OK, OK], 0));
        assert!(!improved(&[FAST, SLOW, FAST], &[OK, OK, OK], 0));
    }
}
