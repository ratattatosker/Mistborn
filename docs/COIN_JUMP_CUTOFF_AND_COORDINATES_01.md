# Coin Jump Cutoff + Coordinate Readout — 2026-10-05 (histórico supersedido)

## Coordinate readout

The main scene now shows the player's world-space coordinates permanently in the upper-right HUD as `X / Y / Z`, sampled at 20 Hz. This is a development aid and does not alter gameplay.

## Coin Jump cutoff

- Coin Jump remains `Space + Space`.
- The thrown coin remains the visible Allomantic cause.
- The coin cannot produce a reaction while airborne.
- When the player returns to the ground, the Coin Jump action is ended immediately and its burst is released.
- While Coin Jump is active, pressing `Space` again is a manual cutoff.
- No changes are made to the shared Steel/Iron/Coin Jump power authority.

## QA intent

The critical regression is: after landing, player vertical velocity must no longer receive Coin Jump's ongoing allomantic response. The manual cutoff must also clear the active Coin Jump state and its action target/visual line.


## Estado
El cutoff automático al aterrizar y la cancelación mediante una nueva pulsación quedan supersedidos por `ALLOMANCY_COIN_JUMP_SPACE_HOLD_04`. El comportamiento vigente es hold/release: mantener `Space` sostiene la reacción y soltarlo la detiene.
