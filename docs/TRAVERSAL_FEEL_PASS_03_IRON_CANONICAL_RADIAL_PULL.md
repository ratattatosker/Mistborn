# Traversal Feel Pass 03 — Canonical Iron Radial Pull

**Build:** Mistborn 004 — Traversal Feel Pass 03  
**Engine:** Godot 4.7.2  
**Scene:** `scenes/traversal_test.tscn`  
**Status:** single active Iron model implemented; subjective feel still requires human playtesting.

## Decision

The active Iron model is continuous radial attraction, not a cable or tether. This is the closer fit to the canonical Allomantic rule: Iron draws metal toward the Allomancer along the line connecting them. The player/target response continues to be resolved by the shared mass and physical-support system.

The old tether experiment is archived in `docs/experiments/`. It is not available through the active Input Map or Inspector.

## Runtime contract

- E's first valid physics tick acquires exactly one target.
- The target remains fixed until E is released.
- No automatic retargeting occurs while E is held.
- The target point is sampled live every physics tick.
- The player reaction direction is explicitly set to the normalized vector from the player's current Allomantic origin to the current target point.
- The attraction direction therefore changes naturally as player and target move; no precomputed flight path or rope length is used.
- Existing velocity is not projected, replaced, or redirected. Iron adds acceleration along the current radial pull axis.
- Gravity remains active. The curved path emerges from radial force, gravity, and carried velocity.
- The shared resolver still chooses whether the player or target receives the reaction based on effective mass and physical support.
- Releasing E stops the force immediately and preserves the acquired momentum. The short release lock only protects horizontal momentum from ordinary air-control rewriting.
- Q/E transitions remain immediate and require the player to release one action and press the other. No cooldown or retargeting layer was added.

## Canonical baseline vs optional game feel

- Upper-cone quadratic boost defaults to `0.0`, so the canonical baseline does not receive an extra upward propulsion multiplier. It remains exposed in the Inspector as an optional game-feel adjustment.
- Contextual lamp-arrival assistance remains available as an optional Inspector experiment, but is disabled by default. The default Iron path therefore remains radial even near mountable lamp targets; natural physical landing on a perch is still possible, but Iron does not take over and guide the player onto it.
- Shared force values, mass resolution, range (35 m), and traversal speed cap (34 m/s) are unchanged.

## Diagnostics

The Iron controller reports current anchor distance; signed radial velocity (positive = moving toward the anchor); tangential velocity; current pull direction and force multiplier; and contextual lamp-arrival status.

The trial recorder writes `user://traversal_trials_v3.csv`, avoiding schema mixing with earlier A/B recordings. It records run duration/band, travelled distance, displacement, average/max speed, air/ground time, power active times and acquisition counts, Coin Jump uses, Steel↔Iron transitions, mean Iron pull distance, mean radial and tangential speeds, maximum tangential speed, and average/maximum camera FOV.

## Controls

- `Q`: Steel
- `E`: Iron
- `Ctrl`: Allomantic Sight
- `F3`: debug overlay
- `F5`: reset to the repeatable North Skaa start
- `F6`: start/stop a trial

F4 no longer changes Iron behavior.

## Validation

The runtime/static validation suite verifies the single active model, radial/tangential velocity decomposition, fixed-target behavior, camera baseline, CSV schema, and the district's physical waypoints. Automated checks do not prove the Iron swing feels good; human playtesting remains required.

## Explicitly not claimed

This is a gameplay implementation inspired by the canonical direction of Iron's pull, not a physically complete Cosmere simulator. The force-distance curve, player mass, speed cap, contextual lamp perch assistance, and traversal comfort are game rules. The tether experiment is not the selected model.
