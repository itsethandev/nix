# Bluetooth gamepads

Pair controllers as usual. When several share an adapter, `modules.nixos.bluetooth-gamepads` can slow a busy controller to reduce stuttering on another. It keeps an adjustment only after checking the effect on all monitored players. It collects packet timing without recording buttons or stick positions.

## Diagnose stuttering

Run `gamepadctl status`. `Rate` counts reports per second over ten seconds. `P50`, `P95` and `P99` show gaps between reports. A high P99 can reveal intermittent stalls. Sparse input alone can also mean inactivity. These figures measure delivery to the computer, excluding game and display latency.

| Status | Meaning |
| --- | --- |
| `Unmonitored` | Lone controller, Bluetooth Low Energy or unsupported link. Monitoring requires a Bluetooth Classic HID device Linux recognizes as a joystick. |
| `Degraded` | Long gaps between reports. |
| `Pending` / `Testing` | Waiting for Bluetooth confirmation / measuring the change. |
| `Adjusted` | The trial improved delivery. A faster controller may now report less often. |

Follow decisions with `journalctl -fu bluetooth-gamepads`. After a failed trial the service can retry in two minutes. On stalls, failed trials, controller changes or shutdown it requests Active mode and retries recovery once. Unconfirmed changes or recovery suspend trials on that adapter until the affected controller disconnects. Restarting the service clears this precaution.

[Safeguards and verification](CONTRIBUTING.md)
