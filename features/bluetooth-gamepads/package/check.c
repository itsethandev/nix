#include <assert.h>
#include "linux.c"

// Exercise the real kernel socket filter and event parser without a radio.
int main(void) {
    int pair[2];
    assert(socketpair(AF_UNIX, SOCK_DGRAM, 0, pair) == 0);
    unsigned char unrelated[] = {4, EVT_CMD_STATUS, 4, 12, 1, 3, 8};
    unsigned char mode[] = {4, EVT_MODE_CHANGE, 6, 0, 52, 0, 2, 20, 0};
    assert(write(pair[0], unrelated, sizeof(unrelated)) == sizeof(unrelated));
    assert(write(pair[0], mode, sizeof(mode)) == sizeof(mode));
    assert(timing_event(pair[1], 51, 0) == -EAGAIN);
    assert(write(pair[0], mode, sizeof(mode)) == sizeof(mode));
    assert(timing_event(pair[1], 52, 0) == 20);
    mode[6] = 0;
    assert(write(pair[0], mode, sizeof(mode)) == sizeof(mode));
    assert(timing_event(pair[1], 52, 0) == 0);

    assert(filter_reports(pair[1], 51) == 0);
    unsigned char report[] = {2, 52, 0x20, 6, 0, 2, 0, 65, 0, 0xa1, 0x30};
    assert(write(pair[0], report, sizeof(report)) == sizeof(report));
    report[1] = 51;
    report[9] = 0xa2;
    assert(write(pair[0], report, sizeof(report)) == sizeof(report));
    report[9] = 0xa1;
    assert(write(pair[0], report, sizeof(report)) == sizeof(report));
    assert(recv(pair[1], report, sizeof(report), MSG_DONTWAIT) == 1);
    assert(recv(pair[1], report, sizeof(report), MSG_DONTWAIT) == -1 && errno == EAGAIN);
}
