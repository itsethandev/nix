# Bluetooth gamepads

Pair controllers as usual. When several share an adapter, `modules.nixos.bluetooth-gamepads` can slow a busy controller to reduce stuttering on another.

- The service checks the effect on all monitored players before keeping an adjustment.
- It collects packet timing without recording buttons or stick positions.

## Diagnose stuttering

Run `gamepadctl status` to inspect input delivery to the computer. The figures exclude game and display latency.

- `Rate` counts reports per second over ten seconds. Sparse input can mean inactivity.
- `P50`, `P95` and `P99` show gaps between reports. A high `P99` can reveal intermittent stalls.

| Status | Meaning |
| --- | --- |
| `Unmonitored` | Lone controller, Bluetooth Low Energy or unsupported link. Monitoring requires a Bluetooth Classic HID device Linux recognizes as a joystick. |
| `Degraded` | Long gaps between reports. |
| `Pending` / `Testing` | Waiting for Bluetooth confirmation / measuring the change. |
| `Adjusted` | The trial improved delivery. A faster controller may now report less often. |

## Follow recovery

Run `journalctl -fu bluetooth-gamepads` to follow service decisions.

- After a failed trial, the service can retry in two minutes.
- On stalls, failed trials, controller changes or shutdown, it requests Active mode and retries recovery once.
- If a change or recovery goes unconfirmed, trials pause on that adapter until the affected controller disconnects. Restarting the service clears this precaution.

[Safeguards and verification](CONTRIBUTING.md)
