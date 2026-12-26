# Bluetooth gamepad safeguards

Preserve Bluetooth pairing, authentication, power management and adapter defaults. Never require a profile, launch command or per-game setup.

## When to intervene

- Wait for device events between games. Observe only controllers sharing an adapter.
- Use passive timing data. Discard input payloads and leave unsupported links alone.
- Require repeated delays on one controller alongside a busy peer. A high rate, steady low rate or single bad sample is insufficient.
- Change one link at a time. Keep a change only if another player's delays improve without a substantial regression elsewhere.
- Reassess when controllers change or performance deteriorates. Never interrupt healthy play to retest a fix.

## Recover automatically

1. On failure or shutdown, undo confirmed changes and verify the result.
2. If the link state is uncertain, stop trials on that adapter.
3. Record enough detail in the journal to diagnose the failure.

## Verify changes

| Scenario | Cases to test |
| --- | --- |
| No intervention | One controller, four healthy controllers, transient gaps |
| Adjustment | Persistent contention, failed second adjustment |
| Stability | Healthy adjusted session longer than ten minutes without interruption |
| Recovery during a trial | Disconnect, missing acknowledgement, shutdown |
| Hardware | Bluetooth restart, suspend and resume |

Report simulated results separately from gameplay observations.
