use crate::linux::Classic;
use std::io;
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::{Arc, mpsc};
use std::thread::{self, JoinHandle};
use std::time::{Duration, Instant};

// The only interval with sustained improvement in the two-controller trials.
// Classic slots are 625 microseconds. Zero denotes Active mode.
const INTERVAL: u16 = 20;
const ACTIVE: u16 = 0;
const ACK: Duration = Duration::from_millis(500);

pub trait Radio {
    fn request(&self, slots: u16) -> bool;
    fn event(&self, timeout: Duration) -> io::Result<Option<u16>>;
}

// Waiting for the adapter must not delay measuring any player's input.
pub struct Timing {
    stop: mpsc::Sender<()>,
    worker: Option<JoinHandle<bool>>,
    confirmed: Arc<AtomicBool>,
}

impl Timing {
    pub fn start(peer: Classic, name: String) -> Self {
        let (stop, rx) = mpsc::channel();
        let confirmed = Arc::new(AtomicBool::new(false));
        let state = confirmed.clone();
        let worker = thread::spawn(move || {
            if let Some(link) = peer.connect() {
                supervise(&link, &name, &rx, &state)
            } else {
                eprintln!("{name}: Classic timing unavailable");
                true
            }
        });
        Self {
            stop,
            worker: Some(worker),
            confirmed,
        }
    }

    pub fn failed(&self) -> bool {
        self.worker.as_ref().unwrap().is_finished()
    }

    pub fn confirmed(&self) -> bool {
        self.confirmed.load(Ordering::Relaxed)
    }
    // False means another trial could compound an unconfirmed change.
    pub fn finish(&mut self) -> bool {
        let _ = self.stop.send(());
        match self.worker.take().unwrap().join() {
            Ok(clean) => clean,
            Err(_) => {
                eprintln!("Timing worker failed; restoration unverified");
                false
            }
        }
    }
}

impl Drop for Timing {
    fn drop(&mut self) {
        if self.worker.is_some() {
            self.finish();
        }
    }
}

fn wait_for_mode(link: &impl Radio) -> io::Result<Option<u16>> {
    let deadline = Instant::now() + ACK;
    while let Some(left) = deadline.checked_duration_since(Instant::now()) {
        if let Some(mode) = link.event(left)? {
            return Ok(Some(mode));
        }
    }
    Ok(None)
}

fn restore(link: &impl Radio, name: &str) -> bool {
    for _ in 0..2 {
        if !link.request(ACTIVE) {
            break;
        }
        if matches!(wait_for_mode(link), Ok(Some(ACTIVE))) {
            eprintln!("{name}: confirmed return to Active mode");
            return true;
        }
    }
    eprintln!("{name}: could not confirm restoration; link may have disconnected");
    false
}

fn supervise(
    link: &impl Radio,
    name: &str,
    stop: &mpsc::Receiver<()>,
    confirmed: &AtomicBool,
) -> bool {
    let mut since = Instant::now();
    let mut requests = 0;
    loop {
        if since.elapsed() >= Duration::from_secs(10) {
            since = Instant::now();
            requests = 0;
        }
        if requests >= 20 || !link.request(INTERVAL) {
            return true;
        }
        requests += 1;
        // Even if shutdown arrives while entry is pending, resolve it first.
        // Never exit a pre-existing mode on an unacknowledged request.
        match wait_for_mode(link) {
            Ok(Some(INTERVAL)) => confirmed.store(true, Ordering::Relaxed),
            Ok(Some(ACTIVE)) => return true,
            Ok(Some(_)) => return restore(link, name),
            result => {
                eprintln!("{name}: no confirmed timing change ({result:?})");
                return false;
            }
        }
        loop {
            if !matches!(stop.try_recv(), Err(mpsc::TryRecvError::Empty)) {
                return restore(link, name);
            }
            match link.event(Duration::from_millis(100)) {
                Ok(None | Some(INTERVAL)) => continue,
                Ok(Some(ACTIVE)) => break,
                Ok(Some(_)) => return false, // Another owner changed the schedule.
                Err(_) => return restore(link, name),
            }
        }
        confirmed.store(false, Ordering::Relaxed);
        // Output traffic can briefly force a link active. Let it settle.
        if !matches!(
            stop.recv_timeout(Duration::from_millis(120)),
            Err(mpsc::RecvTimeoutError::Timeout)
        ) {
            return true;
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::cell::RefCell;
    use std::collections::VecDeque;

    #[derive(Default)]
    struct Fake {
        events: RefCell<VecDeque<u16>>,
        sent: RefCell<Vec<u16>>,
    }

    impl Radio for Fake {
        fn request(&self, slots: u16) -> bool {
            self.sent.borrow_mut().push(slots);
            true
        }
        fn event(&self, _: Duration) -> io::Result<Option<u16>> {
            self.events
                .borrow_mut()
                .pop_front()
                .map(Some)
                .ok_or(io::ErrorKind::BrokenPipe.into())
        }
    }

    #[test]
    fn stop_during_entry_waits_for_confirmation_and_retries_exit() {
        let link = Fake::default();
        link.events
            .borrow_mut()
            .extend([INTERVAL, INTERVAL, ACTIVE]);
        let (tx, rx) = mpsc::channel();
        tx.send(()).unwrap();
        assert!(supervise(&link, "fake", &rx, &AtomicBool::new(false)));
        assert_eq!(*link.sent.borrow(), [INTERVAL, ACTIVE, ACTIVE]);
        assert!(link.events.borrow().is_empty());
    }

    #[test]
    fn receive_error_after_confirmation_still_restores() {
        let link = Fake::default();
        link.events.borrow_mut().push_back(INTERVAL);
        let (_tx, rx) = mpsc::channel();
        assert!(!supervise(&link, "fake", &rx, &AtomicBool::new(false)));
        assert_eq!(*link.sent.borrow(), [INTERVAL, ACTIVE, ACTIVE]);
    }
}
