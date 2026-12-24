# Bluetooth Gamepads

`modules.nixos.bluetooth-gamepads` manages Bluetooth gamepad connections to reduce input latency and stuttering when multiple controllers share an adapter.

## Motivation

Controllers transmit input reports at different frequencies. A high-frequency controller can consume enough communication time to delay reports from other controllers, even when the adapter has sufficient overall capacity.

This module prioritizes consistent responsiveness across all players, balancing connection timing against the capabilities of the available hardware.

## Usage

Pair controllers through your usual Bluetooth settings. The service runs automatically without additional configuration.

It monitors input delivery, detects contention, and tests supported connection timing adjustments. It retains beneficial adjustments, reverts harmful ones, and reassesses performance as controllers connect and disconnect.

Faster controllers may operate at reduced report rates to improve overall responsiveness.

## Diagnostics

```bash
gamepadctl status
```

Example output:

```text
Adapter 1   Controllers: 4   Scheduling: Balanced
Controller                        Rate      P50      P95      P99   Status
DualSense                        80 Hz    12 ms    21 ms    35 ms   Adjusted
Switch Pro                       66 Hz    15 ms    24 ms    39 ms   Normal
Xbox Wireless                    63 Hz    16 ms    22 ms    31 ms   Normal
8BitDo Ultimate                  60 Hz    16 ms    25 ms    38 ms   Normal
```

- **Rate:** Average input reports received per second over a 10-second sample.
- **P50/P95/P99:** Percentiles of time between reports. Higher percentiles reveal intermittent stuttering.
- **Status:** Current monitoring, adjustment, or performance state. Sparse reports can indicate an idle controller.

These metrics measure input delivery to the computer. Button-to-screen latency also depends on the game, rendering pipeline, and display.

Follow service decisions and recovery attempts:

```bash
journalctl -fu bluetooth-gamepads
```

## Compatibility and safeguards

- Monitors Bluetooth Classic and Low Energy gamepads that Linux exposes through `hidraw` and identifies as joysticks.
- Tests a 12.5 ms interval on one busy Bluetooth Classic link per adapter at a time. Low Energy and unsupported links remain under observation.
- Preserves Bluetooth authentication and leaves non-gamepad devices unchanged.
- Restores default timing when the adjustment stops helping, a controller disconnects, or the service stops.
- Collects timing statistics without recording button presses or stick positions.

## Limitations

Adapter firmware, controller capabilities, kernel support, interference, and signal quality constrain performance. The service cannot guarantee a specific latency, report rate, or controller count.

When an adjustment fails, the service reports degraded performance and leaves that controller at its default timing until the set of connected controllers changes.
