# Bluetooth Gamepads

`modules.nixos.bluetooth-gamepads` manages Bluetooth gamepad connections to reduce input latency and stuttering when multiple controllers share an adapter.

## Motivation

Controllers transmit input reports at different frequencies. A high-frequency controller can consume enough communication time to delay reports from other controllers, even when the adapter has sufficient overall capacity.

This module prioritizes consistent responsiveness across all players, balancing connection timing against the capabilities of the available hardware.

## Usage

Pair controllers through your usual Bluetooth settings. The service runs automatically without additional configuration.

When report gaps persist for two 10-second samples, the service can test a 12.5 ms interval on a busy Bluetooth Classic link. It changes one link at a time and checks the effect on every active player before keeping an adjustment or trying another.

Faster controllers may report less often. A brief recheck of default timing after 10 minutes can cause a momentary stutter. A change in the set of controllers starts a fresh assessment.

## Diagnostics

```bash
gamepadctl status
```

Example output:

```text
Adapter 1   Controllers: 4   Scheduling: Adjusted
Controller                        Rate      P50      P95      P99   Status
DualSense                        80 Hz    12 ms    21 ms    35 ms   Adjusted
Switch Pro                       66 Hz    15 ms    24 ms    39 ms   Normal
Xbox Wireless                    63 Hz    16 ms    22 ms    31 ms   Normal
8BitDo Ultimate                  60 Hz    16 ms    25 ms    38 ms   Normal
```

- **Rate:** Average input reports received per second over a 10-second sample.
- **P50/P95/P99:** Percentiles of time between reports. Higher percentiles reveal intermittent stuttering.
- **Status:** `Pending` awaits Bluetooth confirmation. `Testing` measures the change. `Adjusted` indicates a verified improvement. `Degraded` flags long gaps. Sparse or missing reports alone cannot distinguish inactivity from a stall.

These metrics measure input delivery to the computer. Button-to-screen latency also depends on the game, rendering pipeline, and display.

Follow service decisions and recovery attempts:

```bash
journalctl -fu bluetooth-gamepads
```

## Compatibility and safeguards

- Uses kernel timestamps for Bluetooth Classic input packets. Low Energy and unsupported links use `hidraw` for monitoring only.
- Requires Linux to identify the Bluetooth HID device as a joystick. Pairing and adapter-wide settings stay under BlueZ control.
- Preserves Bluetooth authentication and leaves non-gamepad devices unchanged.
- Requests a return to Active mode on stalls, unsuccessful trials, controller changes, or service shutdown. The service checks for confirmation, retries once, and logs unconfirmed recovery.
- Collects timing statistics without recording button presses or stick positions.

## Limitations

Adapter firmware, controller capabilities, kernel support, interference, and signal quality constrain performance. The service cannot guarantee a specific latency, report rate, or controller count.

The service can retry a failed trial after a two-minute cooldown. If the adapter stops responding, reconnect the affected controller to clear its link settings.
