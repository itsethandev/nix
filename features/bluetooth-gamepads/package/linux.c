#include <errno.h>
#include <linux/filter.h>
#include <poll.h>
#include <arpa/inet.h>
#include <signal.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/socket.h>
#include <sys/time.h>
#include <unistd.h>
#include <bluetooth/bluetooth.h>
#include <bluetooth/hci.h>
#include <bluetooth/hci_lib.h>
#include <systemd/sd-device.h>

static volatile sig_atomic_t stopping;

static void stop(int sig) {
    stopping = sig;
}

int running(void) {
    return !stopping;
}

void handle_signals(void) {
    signal(SIGTERM, stop);
    signal(SIGINT, stop);
}

// Subscribe before enumerating sysfs so devices added during startup aren't lost.
static sd_device_monitor *monitor;

int watch_devices(void) {
    int r = sd_device_monitor_new(&monitor);
    if (r >= 0)
        r = sd_device_monitor_filter_add_match_subsystem_devtype(monitor, "input", NULL);
    if (r >= 0)
        r = sd_device_monitor_filter_add_match_subsystem_devtype(monitor, "hid", NULL);
    if (r >= 0)
        r = sd_device_monitor_filter_update(monitor);
    return r < 0 ? r : sd_device_monitor_get_fd(monitor);
}

void drain_devices(void) {
    sd_device *device;
    while (sd_device_monitor_receive(monitor, &device) > 0)
        sd_device_unref(device);
}

int is_joystick(const char *path) {
    sd_device *device;
    const char *value;
    if (sd_device_new_from_syspath(&device, path) < 0)
        return 0;
    int found = sd_device_get_property_value(device, "ID_INPUT_JOYSTICK", &value) >= 0
                && !strcmp(value, "1");
    sd_device_unref(device);
    return found;
}

// Look up the current Classic ACL by address before every command. Handles
// can be reused by a completely different device after a disconnect.
static int classic_handle(int fd, const char *address) {
    struct hci_conn_info_req *req = calloc(1, sizeof(*req) + sizeof(struct hci_conn_info));
    if (!req)
        return -1;
    req->type = ACL_LINK;
    int handle = -1;
    if (str2ba(address, &req->bdaddr) == 0 && ioctl(fd, HCIGETCONNINFO, req) == 0)
        handle = req->conn_info->handle;
    free(req);
    return handle;
}

static int classic_socket(const char *adapter, const char *address, uint16_t *handle) {
    bdaddr_t local;
    if (str2ba(adapter, &local) < 0)
        return -1;
    int id = hci_devid(adapter);
    if (id < 0)
        return -1;
    int fd = hci_open_dev(id);
    if (fd < 0)
        return -1;
    int h = classic_handle(fd, address);
    if (h < 0) {
        close(fd);
        return -1;
    }
    *handle = h;
    return fd;
}

// Keep only HIDP Data/Input packets on this ACL. Truncate them to the HCI
// type byte in the kernel: the daemon needs direction and timestamps only.
static int filter_reports(int fd, uint16_t handle) {
    struct sock_filter code[] = {
        BPF_STMT(BPF_LD | BPF_H | BPF_ABS, 1),
        BPF_JUMP(BPF_JMP | BPF_JEQ | BPF_K, ntohs(htobs(handle | (ACL_START << 12))), 0, 3),
        // HCI type + ACL header + L2CAP header.
        BPF_STMT(BPF_LD | BPF_B | BPF_ABS, 1 + HCI_ACL_HDR_SIZE + 4),
        BPF_JUMP(BPF_JMP | BPF_JEQ | BPF_K, 0xa1, 0, 1),
        BPF_STMT(BPF_RET | BPF_K, 1),
        BPF_STMT(BPF_RET | BPF_K, 0),
    };
    struct sock_fprog program = {.len = sizeof(code) / sizeof(*code), .filter = code};
    return setsockopt(fd, SOL_SOCKET, SO_ATTACH_FILTER, &program, sizeof(program));
}

int open_reports(const char *adapter, const char *address) {
    uint16_t handle;
    int fd = classic_socket(adapter, address, &handle);
    if (fd < 0)
        return -1;
    int on = 1;
    struct hci_filter filter;
    hci_filter_clear(&filter);
    hci_filter_set_ptype(HCI_ACLDATA_PKT, &filter);
    if (filter_reports(fd, handle) ||
        setsockopt(fd, SOL_HCI, HCI_DATA_DIR, &on, sizeof(on)) ||
        setsockopt(fd, SOL_HCI, HCI_TIME_STAMP, &on, sizeof(on)) ||
        setsockopt(fd, SOL_HCI, HCI_FILTER, &filter, sizeof(filter))) {
        close(fd);
        return -1;
    }
    return fd;
}

int64_t report_time(int fd) {
    union {
        struct cmsghdr align;
        char bytes[CMSG_SPACE(sizeof(int)) + CMSG_SPACE(sizeof(struct timeval))];
    } control;
    struct msghdr msg = {.msg_control = control.bytes, .msg_controllen = sizeof(control)};
    if (recvmsg(fd, &msg, MSG_DONTWAIT) < 0)
        return errno == EAGAIN ? 0 : -1;
    struct timeval ts = {0};
    int incoming = 0;
    for (struct cmsghdr *c = CMSG_FIRSTHDR(&msg); c; c = CMSG_NXTHDR(&msg, c)) {
        if (c->cmsg_level != SOL_HCI)
            continue;
        if (c->cmsg_type == HCI_CMSG_DIR && c->cmsg_len >= CMSG_LEN(sizeof(incoming)))
            memcpy(&incoming, CMSG_DATA(c), sizeof(incoming));
        if (c->cmsg_type == HCI_CMSG_TSTAMP && c->cmsg_len >= CMSG_LEN(sizeof(ts)))
            memcpy(&ts, CMSG_DATA(c), sizeof(ts));
    }
    return incoming ? (int64_t)ts.tv_sec * 1000000 + ts.tv_usec : 0;
}

int open_link(const char *adapter, const char *address, uint16_t *handle) {
    int fd = classic_socket(adapter, address, handle);
    if (fd < 0)
        return -1;
    uint16_t policy;
    struct hci_filter filter;
    hci_filter_clear(&filter);
    hci_filter_set_ptype(HCI_EVENT_PKT, &filter);
    hci_filter_set_event(EVT_MODE_CHANGE, &filter);
    // Command Status has no connection handle. Only a Mode Change on this
    // handle can establish whether our request took effect.
    if (hci_read_link_policy(fd, htobs(*handle), &policy, 300) < 0 ||
        !(btohs(policy) & HCI_LP_SNIFF) ||
        setsockopt(fd, SOL_HCI, HCI_FILTER, &filter, sizeof(filter)) < 0) {
        close(fd);
        return -1;
    }
    return fd;
}

int set_timing(int fd, const char *address, uint16_t handle, uint16_t slots) {
    if (classic_handle(fd, address) != handle)
        return -1;
    if (!slots) {
        exit_sniff_mode_cp cp = {.handle = htobs(handle)};
        return hci_send_cmd(fd, OGF_LINK_POLICY, OCF_EXIT_SNIFF_MODE, sizeof(cp), &cp);
    }
    sniff_mode_cp cp = {.handle = htobs(handle), .min_interval = htobs(slots),
                        .max_interval = htobs(slots), .attempt = htobs(1)};
    return hci_send_cmd(fd, OGF_LINK_POLICY, OCF_SNIFF_MODE, sizeof(cp), &cp);
}

// Return the negotiated interval in slots, zero for Active, or a negative errno.
int timing_event(int fd, uint16_t handle, int timeout_ms) {
    unsigned char packet[HCI_MAX_EVENT_SIZE];
    struct pollfd p = {.fd = fd, .events = POLLIN};
    int ready = poll(&p, 1, timeout_ms);
    if (ready <= 0)
        return ready < 0 ? -errno : -EAGAIN;
    for (;;) {
        ssize_t n = recv(fd, packet, sizeof(packet), MSG_DONTWAIT);
        if (n < 0)
            return -errno;
        if (!n)
            return -ENOTCONN;
        if (n < 3 + EVT_MODE_CHANGE_SIZE || packet[1] != EVT_MODE_CHANGE)
            continue;
        evt_mode_change event;
        memcpy(&event, packet + 3, sizeof(event));
        if (btohs(event.handle) != handle)
            continue;
        if (event.status)
            return -ECONNREFUSED;
        if (event.mode == 0)
            return 0;
        return event.mode == 2 ? btohs(event.interval) : -EOPNOTSUPP;
    }
}
