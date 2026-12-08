# Traversal Feel Pass 04 — Camera, Sight, Steel and Coin Contact

**Build:** Mistborn 004 — Traversal Feel Pass 04  
**Engine:** Godot 4.7.2  
**Scene:** `scenes/traversal_test.tscn`  
**Status:** implemented and runtime-checked; subjective camera, aiming and Coin Jump feel still require human playtesting.

## Purpose

Improve readability and consistency around fast traversal without changing the core Iron radial-pull contract or adding automatic steering. The changes focus on camera framing during carried momentum, selected-target range feedback, neutral Steel direction, and more accurate coin/surface contact.

## Camera

- FOV is driven by the player's full 3D speed, not merely by holding Steel or Iron.
- Default FOV baseline is 70 degrees; configured high-speed target is 86 degrees at 34 m/s.
- Speed framing begins at 8 m/s and eases toward the high-speed target at the configured full-speed threshold.
- If the player releases Steel/Iron while still airborne and fast, the speed framing continues while the carried velocity remains above threshold. It no longer snaps to base FOV simply because the power input ended.
- A small velocity look-ahead translates the camera pivot up to 1.15 m. It follows the travel vector in player-local horizontal space, without rotating the camera or changing player velocity/target acquisition.
- The camera debug state exposes whether dynamic framing is active and the current look-ahead distance.
- `reset_for_playtest()` clears dynamic framing state and look-ahead. Camera framing has no authority over traversal physics.

## Steel

- Airborne vertical vector-bending assistance now defaults to `vertical_assist_strength = 0.0`.
- The optional Inspector parameter remains available for controlled experiments, but the default Steel reaction is not biased upward by that assistance.
- Target acquisition, fixed target-per-press behavior, shared force resolver and force model are otherwise unchanged.

## Allomantic Sight

- The selected target's name label can show a live distance hint in metres, formatted to one decimal place.
- The hint refreshes at 20 Hz while Sight, a lock, or an active allomantic action makes the selected target relevant.
- Non-selected preview targets do not all receive distance labels, avoiding a cluttered screen.
- The hint is cleared when the target is no longer the current relevant target or Sight/lock/action no longer requires it.
- This is a readability cue only; it does not change selection priority, target identity, acquisition, force or range.

## Coin contact

- Coin ray-hit correction now places the coin centre outside the contacted surface by the cylinder's support extent along the collision normal plus a small numerical margin.
- The support extent uses coin radius and thickness, accounting for the impact normal relative to the coin's local cylinder axis.
- Coin visual `look_at()` chooses a non-colinear up axis when the surface normal is almost vertical, avoiding a degenerate camera-independent orientation.
- The physical resolver, special drop gravity, Steel force and actual floor-contact gate are not changed by this correction.

## Debug and measurement

- F3 shows dynamic camera framing and look-ahead distance; the targeting diagnostics show selected-target distance.
- F6 still writes to `user://traversal_trials_v3.csv`.
- Trial bands (`SHORT_8_12`, `MEDIUM_15_25`, `LONG_30_45`) are descriptive buckets for comparing recorded runs. They are not proven optimal traversal durations or enforced timers.

## What this pass does not implement

- Allomantic Focus/world slow motion is not implemented.
- No automatic retargeting, target cycling, automatic steering, camera yaw takeover, or new Steel/Iron cooldown was added.
- No subjective claim is made that the camera, Sight range label, Steel response, or Coin Jump now feels final.

## Validation

- Traversal Feel Pass 04 runtime checks: 16/16 passed.
- Traversal district static checks: 14/14 passed.
- Godot 4.7.2 editor scan: exit 0, no script parse errors.
- Python tooling/tests compile check: passed.
- Player Core suite: 21 PASS / 13 FAIL. The same 13 failures were present in the recorded Pass 03 result; see `docs/historico/VALIDATION_REPORT.md`. This suite is not clean and must not be represented as fully passing.
- Headless dummy renderer still reports resource/RID cleanup warnings on shutdown. These occur after the runtime test markers and need a separate renderer/harness investigation.

Automated checks verify contracts and calculations, not perceived control quality. Manual steps are in `docs/historico/PLAYTEST_VERIFICATION_PASS_04.md`.
