use crate::timing::Radio;
use std::ffi::{CString, c_char, c_int};
use std::fs;
use std::io;
use std::os::fd::{AsRawFd, FromRawFd, OwnedFd};
use std::path::{Path, PathBuf};
use std::time::Duration;

unsafe extern "C" {
    fn handle_signals();
    fn running() -> c_int;
    fn watch_devices() -> c_int;
    fn drain_devices();
    fn is_joystick(path: *const c_char) -> c_int;
    fn open_reports(adapter: *const c_char, address: *const c_char) -> c_int;
    fn report_time(fd: c_int) -> i64;
    fn open_link(adapter: *const c_char, address: *const c_char, handle: *mut u16) -> c_int;
    fn set_timing(fd: c_int, address: *const c_char, handle: u16, slots: u16) -> c_int;
    fn timing_event(fd: c_int, handle: u16, timeout_ms: c_int) -> c_int;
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

fn joystick(path: PathBuf) -> bool {
    if !path
        .file_name()
        .unwrap()
        .as_encoded_bytes()
        .starts_with(b"event")
    {
        return false;
    }
    let Ok(real) = path.canonicalize() else {
        return false;
    };
    let s = CString::new(real.as_os_str().as_encoded_bytes()).unwrap();
    unsafe { is_joystick(s.as_ptr()) != 0 }
}

#[derive(Clone)]
pub struct Classic {
    adapter: CString,
    address: CString,
}

pub struct Device {
    pub path: PathBuf,
    pub name: String,
    pub adapter: String,
    pub peer: Classic,
    reports: Option<OwnedFd>,
}

impl Device {
    pub fn open(path: PathBuf) -> Option<Self> {
        if !children(&path.join("input"))
            .flat_map(|p| children(&p))
            .any(joystick)
        {
            return None;
        }
        let info = fs::read_to_string(path.join("uevent")).ok()?;
        let field = |key| {
            info.lines()
                .find_map(|line| line.strip_prefix(key))
                .unwrap_or("")
        };
        let name = field("HID_NAME=")
            .chars()
            .filter(|c| !c.is_control())
            .take(48)
            .collect();
        let adapter = field("HID_PHYS=").to_ascii_uppercase();
        let peer = Classic {
            adapter: CString::new(adapter.as_str()).ok()?,
            address: CString::new(field("HID_UNIQ=")).ok()?,
        };
        Some(Self {
            path,
            name,
            adapter,
            peer,
            reports: None,
        })
    }

    pub fn monitor(&mut self, shared: bool) {
        if !shared {
            self.reports = None;
        } else if self.reports.is_none() {
            let fd =
                unsafe { open_reports(self.peer.adapter.as_ptr(), self.peer.address.as_ptr()) };
            if fd >= 0 {
                self.reports = Some(unsafe { OwnedFd::from_raw_fd(fd) });
            }
        }
    }

    pub fn monitored(&self) -> bool {
        self.reports.is_some()
    }
}

#[repr(C)]
struct PollFd {
    fd: c_int,
    events: i16,
    revents: i16,
}

pub fn watch() -> io::Result<c_int> {
    let fd = unsafe { watch_devices() };
    if fd < 0 {
        Err(io::Error::from_raw_os_error(-fd))
    } else {
        Ok(fd)
    }
}

pub fn reports(
    devices: &[&Device],
    watch: c_int,
    rescan: &mut bool,
) -> io::Result<Vec<io::Result<Option<Duration>>>> {
    let mut fds: Vec<_> = devices
        .iter()
        .map(|d| PollFd {
            fd: d.reports.as_ref().map_or(-1, AsRawFd::as_raw_fd),
            events: 1,
            revents: 0,
        })
        .collect();
    let timeout = if fds.iter().any(|f| f.fd >= 0) {
        100
    } else {
        5000
    };
    fds.push(PollFd {
        fd: watch,
        events: 1,
        revents: 0,
    });
    if unsafe { poll(fds.as_mut_ptr(), fds.len(), timeout) } < 0 {
        let err = io::Error::last_os_error();
        if err.kind() != io::ErrorKind::Interrupted {
            return Err(err);
        }
    }
    match fds.pop().unwrap().revents {
        0 => (),
        1 => {
            unsafe { drain_devices() };
            *rescan = true;
        }
        _ => return Err(io::Error::other("Device monitor unavailable")),
    }
    Ok(fds
        .into_iter()
        .map(|fd| match fd.revents {
            0 => Ok(None),
            1 => match unsafe { report_time(fd.fd) } {
                -1 => Err(io::Error::last_os_error()),
                0 => Ok(None),
                us => Ok(Some(Duration::from_micros(us as u64))),
            },
            _ => Err(io::ErrorKind::NotConnected.into()),
        })
        .collect())
}

pub struct Link {
    fd: OwnedFd,
    address: CString,
    handle: u16,
}

impl Classic {
    pub fn connect(self) -> Option<Link> {
        let mut handle = 0;
        let fd = unsafe { open_link(self.adapter.as_ptr(), self.address.as_ptr(), &mut handle) };
        if fd < 0 {
            return None;
        }
        Some(Link {
            fd: unsafe { OwnedFd::from_raw_fd(fd) },
            address: self.address,
            handle,
        })
    }
}

impl Radio for Link {
    fn request(&self, slots: u16) -> bool {
        unsafe {
            set_timing(
                self.fd.as_raw_fd(),
                self.address.as_ptr(),
                self.handle,
                slots,
            ) == 0
        }
    }

    fn event(&self, timeout: Duration) -> io::Result<Option<u16>> {
        let slots = unsafe {
            timing_event(
                self.fd.as_raw_fd(),
                self.handle,
                timeout.as_millis() as c_int,
            )
        };
        if slots >= 0 {
            return Ok(Some(slots as u16));
        }
        let error = io::Error::from_raw_os_error(-slots);
        match error.kind() {
            io::ErrorKind::WouldBlock | io::ErrorKind::Interrupted => Ok(None),
            _ => Err(error),
        }
    }
}
