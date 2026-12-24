# Bluetooth Gamepads

`modules.nixos.bluetooth-gamepads` manages Bluetooth gamepad connections to reduce input latency and stuttering when multiple controllers share an adapter.

## Motivation

Controllers transmit input reports at different frequencies. A high-frequency controller can consume enough communication time to delay reports from other controllers, even when the adapter has sufficient overall capacity.

This module prioritizes consistent responsiveness across all players, balancing connection timing against the capabilities of the available hardware.

## Usage

Pair controllers through your usual Bluetooth settings. The service runs automatically without additional configuration.

When multiple controllers share an adapter, the service looks for irregular delays on the same controller across two consecutive 10-second samples. It can test a 12.5 ms interval on a busy Bluetooth Classic peer and check the effect on all active, monitored controllers.

Faster controllers may report less often. The service keeps successful adjustments while performance holds and reassesses when controllers connect or disconnect.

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
Xbox Wireless                    Unmonitored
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

- Uses kernel timestamps for Bluetooth Classic input packets. A lone controller, Low Energy controllers and unsupported links appear as `Unmonitored` without timing statistics.
- Requires Linux to identify the Bluetooth HID device as a joystick. Pairing and adapter-wide settings stay under BlueZ control.
- Preserves Bluetooth authentication and leaves non-gamepad devices unchanged.
- Requests a return to Active mode on stalls, unsuccessful trials, controller changes, or service shutdown. The service checks for confirmation, retries once, and logs unconfirmed recovery.
- Collects timing statistics without recording button presses or stick positions.

## Limitations

Adapter firmware, controller capabilities, kernel support, interference, and signal quality constrain performance. The service cannot guarantee a specific latency, report rate, or controller count.

The service can retry an unsuccessful trial after two minutes. If it cannot confirm a timing change or recovery, it suspends new trials on that adapter until the affected controller disconnects. A service restart clears this precaution.

See the [design contract](CONTRIBUTING.md) before changing the module.
