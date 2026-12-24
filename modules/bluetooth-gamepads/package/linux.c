#include <errno.h>
#include <signal.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/socket.h>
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

int open_link(const char *adapter, const char *address, uint16_t *handle) {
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
    uint16_t policy;
    struct hci_filter filter;
    hci_filter_clear(&filter);
    hci_filter_set_ptype(HCI_EVENT_PKT, &filter);
    hci_filter_set_event(EVT_MODE_CHANGE, &filter);
    hci_filter_set_event(EVT_CMD_STATUS, &filter);
    hci_filter_set_opcode(htobs(cmd_opcode_pack(OGF_LINK_POLICY, OCF_SNIFF_MODE)), &filter);
    if (h < 0 || hci_read_link_policy(fd, htobs(h), &policy, 300) < 0 ||
        !(btohs(policy) & HCI_LP_SNIFF) ||
        setsockopt(fd, SOL_HCI, HCI_FILTER, &filter, sizeof(filter)) < 0) {
        close(fd);
        return -1;
    }
    *handle = h;
    return fd;
}

int set_timing(int fd, const char *address, uint16_t handle, int enable) {
    if (classic_handle(fd, address) != handle)
        return -1;
    if (!enable) {
        exit_sniff_mode_cp cp = {.handle = htobs(handle)};
        return hci_send_cmd(fd, OGF_LINK_POLICY, OCF_EXIT_SNIFF_MODE, sizeof(cp), &cp);
    }
    // 20 Bluetooth slots of 625 microseconds each.
    sniff_mode_cp cp = {.handle = htobs(handle), .min_interval = htobs(20),
                        .max_interval = htobs(20), .attempt = htobs(1)};
    return hci_send_cmd(fd, OGF_LINK_POLICY, OCF_SNIFF_MODE, sizeof(cp), &cp);
}

// Only mode changes and command acknowledgements reach this socket.
int timing_event(int fd, uint16_t handle) {
    unsigned char packet[HCI_MAX_EVENT_SIZE];
    for (;;) {
        ssize_t n = recv(fd, packet, sizeof(packet), MSG_DONTWAIT);
        if (n < 0 && errno == EAGAIN)
            return 0;
        if (n < 3)
            return -1;
        if (packet[1] == EVT_CMD_STATUS && n >= 7 && packet[3])
            return -1;
        if (packet[1] != EVT_MODE_CHANGE || n < 3 + EVT_MODE_CHANGE_SIZE)
            continue;
        evt_mode_change event;
        memcpy(&event, packet + 3, sizeof(event));
        if (btohs(event.handle) != handle)
            continue;
        if (event.status)
            return -1;
        if (event.mode == 0)
            return 1;
        return event.mode == 2 && btohs(event.interval) == 20 ? 2 : -2;
    }
}
