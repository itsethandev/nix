use std::time::{Duration, Instant};

pub const WINDOW: Duration = Duration::from_secs(10);
const P95_LIMIT: u64 = 90;
const P99_LIMIT: u64 = 150;

#[derive(Default)]
pub struct Sample {
    pub last: Option<Instant>,
    timestamp: Option<Duration>,
    gaps: Vec<Duration>,
}

impl Sample {
    pub fn report(&mut self, timestamp: Duration, now: Instant) {
        self.last = Some(now);
        if let Some(previous) = self.timestamp.replace(timestamp)
            && let Some(gap) = timestamp.checked_sub(previous)
        {
            self.gaps.push(gap);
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
        self.hz >= 8 || (self.hz >= 3 && self.p50 <= 80)
    }

    pub fn degraded(self) -> bool {
        self.streaming() && (self.p95 >= P95_LIMIT || self.p99 >= P99_LIMIT)
    }
}

pub fn candidates(previous: &[Stats], stats: &[Stats]) -> Vec<usize> {
    // A naturally slow, regular stream can cross the absolute gap limits.
    // Require bursts of late reports on the same peer in both windows.
    let late = |s: Stats| s.degraded() && (s.p95 >= 2 * s.p50 || s.p99 >= 3 * s.p50);
    let busy = |s: Stats| s.hz > 80 || (s.hz >= 50 && s.degraded());
    let mut targets: Vec<_> = (0..stats.len())
        .filter(|&i| {
            busy(previous[i])
                && busy(stats[i])
                && stats
                    .iter()
                    .enumerate()
                    .any(|(j, s)| j != i && late(previous[j]) && late(*s))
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
            && ((old.p95 >= P95_LIMIT && new.p95 * 4 <= old.p95 * 3)
                || (old.p99 >= P99_LIMIT && new.p99 * 4 <= old.p99 * 3))
        {
            helped = true;
        }
    }
    helped
}

// Each trial changes one sender relative to the last accepted configuration.
// Removing the newest step returns to that configuration, not to all defaults.
pub struct Step {
    pub target: usize,
    pub baseline: Vec<Stats>,
    pub verified: bool,
    misses: u8,
}

impl Step {
    pub fn new(target: usize, baseline: Vec<Stats>) -> Self {
        Self {
            target,
            baseline,
            verified: false,
            misses: 0,
        }
    }

    pub fn evaluate(&mut self, sample: &[Stats]) -> Decision {
        if improved(&self.baseline, sample, self.target) {
            self.misses = 0;
            if !self.verified {
                self.verified = true;
                return Decision::Keep;
            }
            return Decision::Explore;
        }
        self.misses += 1;
        if !self.verified || self.misses >= 2 {
            Decision::Revert
        } else {
            Decision::Observe
        }
    }
}

#[derive(Debug, PartialEq)]
pub enum Decision {
    Keep,
    Explore,
    Observe,
    Revert,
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
            sample.report(Duration::from_millis(i * 10), start);
        }
        let first = sample.finish(Duration::from_secs(1));
        assert_eq!((first.hz, first.p95), (100, 10));
        sample.report(Duration::from_millis(1250), start);
        assert_eq!(sample.finish(WINDOW).p99, 250);
        assert!(!sample.finish(WINDOW).streaming());
    }

    #[test]
    fn needs_both_contention_and_a_busy_sender() {
        let candidates = |s: &[Stats]| candidates(s, s);
        assert_eq!(candidates(&[FAST, SLOW, OK, FAST]), [0, 3]);
        assert_eq!(candidates(&[Stats { hz: 60, ..SLOW }; 4]), [0, 1, 2, 3]);
        assert_eq!(candidates(&[FAST, Stats { hz: 4, ..SLOW }]), [0]);
        assert!(candidates(&[FAST, OK, Stats::default()]).is_empty());
        assert!(candidates(&[FAST, Stats { hz: 2, ..SLOW }]).is_empty());
        assert!(candidates(&[SLOW]).is_empty());
    }

    #[test]
    fn leave_regular_slow_streams_and_transient_gaps_alone() {
        let steady = Stats {
            hz: 10,
            p50: 100,
            p95: 102,
            p99: 105,
        };
        for healthy in [[FAST, steady], [FAST, OK], [FAST, FAST], [OK, OK]] {
            assert!(candidates(&healthy, &healthy).is_empty());
            assert!(candidates(&healthy, &[FAST, SLOW]).is_empty());
        }
        assert!(candidates(&[FAST, SLOW, OK], &[FAST, OK, SLOW]).is_empty());
        assert!(candidates(&[FAST; 4], &[FAST; 4]).is_empty());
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

    #[test]
    fn four_players_can_keep_the_first_improvement_when_the_second_fails() {
        let mut first = Step::new(0, vec![FAST, SLOW, FAST, SLOW]);
        let better = [OK, OK, FAST, SLOW];
        assert_eq!(first.evaluate(&better), Decision::Keep);
        assert_eq!(first.evaluate(&better), Decision::Explore);
        assert_eq!(candidates(&better, &better), [2]);
        let mut second = Step::new(2, better.to_vec());
        assert_eq!(second.evaluate(&[OK, SLOW, OK, OK]), Decision::Revert);
        assert_eq!(first.evaluate(&better), Decision::Explore);
        assert_eq!(
            Step::new(2, better.to_vec()).evaluate(&[OK; 4]),
            Decision::Keep
        );
    }

    #[test]
    fn one_noisy_window_does_not_discard_a_verified_schedule() {
        let mut step = Step::new(0, vec![FAST, SLOW]);
        assert_eq!(step.evaluate(&[OK, OK]), Decision::Keep);
        assert_eq!(step.evaluate(&[FAST, SLOW]), Decision::Observe);
        assert_eq!(step.evaluate(&[OK, OK]), Decision::Explore);
        assert_eq!(step.evaluate(&[FAST, SLOW]), Decision::Observe);
        assert_eq!(step.evaluate(&[FAST, SLOW]), Decision::Revert);
    }
}
