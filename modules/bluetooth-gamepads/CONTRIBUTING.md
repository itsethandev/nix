# Bluetooth gamepads: invisible design

Players pair their controllers as usual and start playing. Enabling the module should be the only extra step. Keep diagnostics optional. A player with a healthy connection should have no reason to notice the service.

## Design contract

- **Leave ordinary Bluetooth in control.** Preserve pairing, authentication, power management and adapter defaults. Never require a profile, launch command or per-game setup.
- **Observe only when controllers share an adapter.** Wait for device events between games. Use passive timing data. Leave unsupported links alone and discard input payloads.
- **Require evidence before intervening.** A high report rate, a steady low rate or one bad sample is insufficient. Look for repeated delays on the same controller alongside a busy peer.
- **Protect every player.** Change one link at a time. Keep a change only when another player's delays improve without a substantial regression elsewhere. Never interrupt healthy play to test whether a fix is still needed.
- **Recover automatically.** Reassess when controllers change or performance deteriorates. On failure or shutdown, undo confirmed changes and check the result. If the link state is uncertain, stop experimenting on that adapter. Leave enough information in the journal to diagnose the failure.

## Verify changes

Test both action and inaction. Include a lone controller, four healthy controllers, transient gaps, persistent contention and a failed second adjustment. Run a healthy adjusted session beyond ten minutes to catch periodic interruptions.

Exercise disconnects, missing acknowledgements and shutdown during a trial. On hardware, also check Bluetooth restarts and suspend/resume. Report simulated results separately from gameplay observations.
