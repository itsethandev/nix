use std::ffi::{CString, c_char, c_int};
use std::fs::{self, File};
use std::io::{self, Read};
use std::os::fd::{AsRawFd, FromRawFd, OwnedFd};
use std::path::{Path, PathBuf};
use std::time::{Duration, Instant};

unsafe extern "C" {
    fn handle_signals();
    fn running() -> c_int;
    fn is_joystick(path: *const c_char) -> c_int;
    fn open_link(adapter: *const c_char, address: *const c_char, handle: *mut u16) -> c_int;
    fn set_timing(fd: c_int, address: *const c_char, handle: u16, enable: c_int) -> c_int;
    fn timing_event(fd: c_int, handle: u16) -> c_int;
    fn poll(fds: *mut PollFd, count: usize, timeout: c_int) -> c_int;
}

pub fn install_shutdown_handler() {
    unsafe { handle_signals() }
}

pub fn running_service() -> bool {
    unsafe { running() != 0 }
}

fn children(path: &Path) -> impl Iterator<Item = PathBuf> + use<> {
    fs::read_dir(path)
        .into_iter()
        .flatten()
        .flatten()
        .map(|e| e.path())
}

pub fn devices() -> impl Iterator<Item = PathBuf> {
    children(Path::new("/sys/bus/hid/devices")).filter(|p| {
        p.file_name()
            .unwrap()
            .as_encoded_bytes()
            .starts_with(b"0005:")
    })
}

pub struct Device {
    pub path: PathBuf,
    pub name: String,
    pub adapter: String,
    address: CString,
    reports: File,
}

impl Device {
    pub fn open(path: PathBuf) -> Option<Self> {
        let joystick = children(&path.join("input"))
            .flat_map(|p| children(&p))
            .any(|p| {
                if !p
                    .file_name()
                    .unwrap()
                    .as_encoded_bytes()
                    .starts_with(b"event")
                {
                    return false;
                }
                let Ok(real) = p.canonicalize() else {
                    return false;
                };
                let s = CString::new(real.as_os_str().as_encoded_bytes()).unwrap();
                unsafe { is_joystick(s.as_ptr()) != 0 }
            });
        if !joystick {
            return None;
        }
        let raw = children(&path.join("hidraw")).next()?;
        let info = fs::read_to_string(path.join("uevent")).ok()?;
        let field = |key| {
            info.lines()
                .find_map(|line| line.strip_prefix(key))
                .unwrap_or("")
        };
        let reports = File::open(Path::new("/dev").join(raw.file_name()?)).ok()?;
        let name = field("HID_NAME=")
            .chars()
            .filter(|c| !c.is_control())
            .take(48)
            .collect();
        let adapter = field("HID_PHYS=").to_ascii_uppercase();
        let address = CString::new(field("HID_UNIQ=")).ok()?;
        Some(Self {
            path,
            name,
            adapter,
            address,
            reports,
        })
    }
}

#[repr(C)]
struct PollFd {
    fd: c_int,
    events: i16,
    revents: i16,
}

// hidraw delivers a whole report per read, discarding bytes beyond the buffer.
// Consume only the first byte and never interpret or store its value.
pub fn reports(devices: &[&Device]) -> io::Result<Vec<io::Result<bool>>> {
    let mut fds: Vec<_> = devices
        .iter()
        .map(|d| PollFd {
            fd: d.reports.as_raw_fd(),
            events: 1,
            revents: 0,
        })
        .collect();
    let timeout = if fds.is_empty() { 1000 } else { 100 };
    if unsafe { poll(fds.as_mut_ptr(), fds.len(), timeout) } < 0 {
        let err = io::Error::last_os_error();
        if err.kind() != io::ErrorKind::Interrupted {
            return Err(err);
        }
    }
    Ok(devices
        .iter()
        .zip(fds)
        .map(|(d, fd)| {
            if fd.revents == 0 {
                return Ok(false);
            }
            (&d.reports).read_exact(&mut [0])?;
            Ok(true)
        })
        .collect())
}

enum Mode {
    Pending(Instant),
    Scheduled,
    Active(Instant),
    Rejected,
}

pub struct Link {
    fd: OwnedFd,
    address: CString,
    handle: u16,
    mode: Mode,
    requests: u32,
    since: Instant,
}

impl Link {
    pub fn start(device: &Device) -> Option<Self> {
        let adapter = CString::new(device.adapter.as_str()).ok()?;
        let mut handle = 0;
        let fd = unsafe { open_link(adapter.as_ptr(), device.address.as_ptr(), &mut handle) };
        if fd < 0 {
            return None;
        }
        let mut link = Self {
            fd: unsafe { OwnedFd::from_raw_fd(fd) },
            address: device.address.clone(),
            handle,
            mode: Mode::Rejected,
            requests: 0,
            since: Instant::now(),
        };
        link.request().then_some(link)
    }

    fn set(&self, enable: bool) -> bool {
        unsafe {
            set_timing(
                self.fd.as_raw_fd(),
                self.address.as_ptr(),
                self.handle,
                enable.into(),
            ) == 0
        }
    }

    fn request(&mut self) -> bool {
        if self.since.elapsed() >= Duration::from_secs(10) {
            self.since = Instant::now();
            self.requests = 0;
        }
        // Stop if the host or controller keeps overriding this schedule.
        if self.requests >= 20 || !self.set(true) {
            return false;
        }
        self.requests += 1;
        self.mode = Mode::Pending(Instant::now());
        true
    }

    pub fn maintain(&mut self) -> bool {
        loop {
            match unsafe { timing_event(self.fd.as_raw_fd(), self.handle) } {
                0 => break,
                1 => self.mode = Mode::Active(Instant::now()),
                2 => self.mode = Mode::Scheduled,
                -2 => return false,
                _ => {
                    self.mode = Mode::Rejected;
                    return false;
                }
            }
        }
        match self.mode {
            Mode::Pending(t) => t.elapsed() < Duration::from_secs(1),
            Mode::Active(t) if t.elapsed() >= Duration::from_millis(120) => self.request(),
            _ => true,
        }
    }
}

impl Drop for Link {
    fn drop(&mut self) {
        if matches!(self.mode, Mode::Scheduled | Mode::Pending(_)) && !self.set(false) {
            eprintln!("Could not request default timing; link may have disconnected");
        }
    }
}
