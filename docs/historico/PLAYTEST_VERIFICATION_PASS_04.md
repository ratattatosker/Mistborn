# Playtest Verification — Pass 04

**Build:** Mistborn 004 — Traversal Feel Pass 04  
**Purpose:** verify player-facing behaviour that automated tests cannot establish.  
**Do not treat the suggested durations below as targets the player must obey.** They are buckets for comparing repeated trials.

## Before starting

1. Open the project with Godot 4.7.2 and run `scenes/traversal_test.tscn`.
2. Use the same input device, camera sensitivity and graphics settings across comparisons.
3. Press F5 to reset to the North Skaa starting pad. Do not reset while a power or recording is active; release Q/E and stop F6 first.
4. Press F3 to show the debug panel. Note player speed, FOV, camera dynamic-framing state, look-ahead distance, selected target and its distance.
5. Press F6 to start a trial and F6 again to save it. The CSV is `user://traversal_trials_v3.csv`.

## A. Camera framing and comfort

### A1 — Powers while stationary

- Reset to North Skaa and remain still.
- Press and release Q and E against a valid target without moving.
- Expected: FOV stays close to the 70-degree base; activating a power alone must not create the old sudden wide-angle effect.
- Record any visible camera pull, pop, tilt or distracting movement.

### A2 — Acceleration and coasting

- Build speed with a jump and Steel/Iron interaction.
- Observe framing around 8, 15, 25 and, only if reached safely, 34 m/s.
- Release the power while still airborne and moving quickly.
- Expected: FOV and velocity look-ahead persist while the character is coasting above the speed threshold, then ease back as speed falls or the character lands.
- Check whether the look-ahead helps you see the next useful anchor or instead pulls the view away from where you need to aim.

### A3 — Manual camera authority

- Repeat a fast lateral change of direction while moving the mouse continuously.
- Expected: camera yaw/pitch remain under player control. The camera may reframe, but must not rotate itself so aggressively that aiming becomes difficult.
- Note whether camera lag, banking, distance or FOV creates nausea, tunnel vision or loss of spatial judgement.

## B. Allomantic Sight target distance

- Toggle Sight with Ctrl.
- Select a single target and approach/retreat while keeping it selected.
- Expected: only the selected/relevant target displays its name and a distance in metres; the number changes smoothly enough to read.
- Release the power, clear/change the target, and toggle Sight off.
- Expected: stale distance text disappears when the target is no longer relevant. Preview targets should not all display distance labels simultaneously.
- Check readability at close range, at 20–35 m, while airborne, and against bright/detailed backgrounds.

## C. Steel without hidden vertical steering

- Test a fixed anchor in front, behind and to the side, first on the ground and then in the air.
- Hold Q, then release and press Q again to acquire a new target.
- Expected: one target remains fixed during each held interaction; no target changes by itself while Q is held.
- With the default Inspector value `vertical_assist_strength = 0.0`, verify that the force direction follows the selected target/resolver rather than being artificially bent upward.
- Observe whether ascent becomes too difficult without the old assistance. Do not change the default permanently based on one attempt; record where the baseline feels weak.

## D. Iron radial pull and momentum

- Use E on a heavy anchored object while already moving sideways.
- Try a short pull, a sustained pull, and a release near the point where you want to leave the anchor.
- Expected: acceleration points along the current player-to-target radial line; existing tangential/vertical velocity is preserved rather than overwritten.
- Repeat at moderate speed and at the highest safe speed you can reach.
- Watch F3 radial and tangential components. A curved path should emerge from force + momentum + gravity; Iron must not behave like a rigid rope or automatically land you on a lamp.
- Check target identity throughout the held input. A new target can be acquired only after releasing E and pressing again.

## E. Coin Jump collision and response

- Perform the normal Space jump, then trigger the existing second-Space Coin Jump interaction.
- Watch the coin on descent and at contact with a floor, wall and sloped surface if available.
- Expected: the coin remains visible, does not visibly embed in the contacted collider, and its centre sits outside the surface according to its physical radius/thickness.
- Verify that the player response occurs only after actual physical floor support is confirmed, not merely because a ray is close to the floor.
- Release Space before contact and after contact; verify force stops immediately while the coin retains its physical lifecycle as specified.
- Repeat the interaction to check that the previous coin does not unexpectedly vanish or steal the new interaction.

## F. Duration and repeatability trials

Use F5 between runs and F6 for each separate recording. Compare several routes instead of trying to force one fixed route length.

| Trial label | Duration bucket | What to observe |
|---|---:|---|
| Short | 8–12 s | Can the player complete a satisfying local sequence without feeling rushed? |
| Medium | 15–25 s | Can the player chain several different anchors and decisions while keeping flow? |
| Long | 30–45 s | Does the route remain engaging, or does it become repetitive/fatiguing? |

These are experimental buckets, not research-proven optimal durations. The CSV records the actual duration, distance, displacement, average/maximum speed, air/ground time, time over speed thresholds, Steel/Iron active time and acquisitions, Coin Jump count, power transitions, radial/tangential Iron speed and camera FOV.

For each bucket, try at least three runs if practical. Avoid changing several Inspector values between runs. If you change a value, make a separate condition and record it.

## G. What to write down

For every notable issue, note:

- Trial duration and approximate route.
- Speed at the moment the problem occurred.
- Which power was active and which target was selected.
- Whether the problem was control, target readability, camera, collision, or performance.
- Whether it happened once or repeatedly.
- Whether the same action felt good on the second attempt.

Useful qualitative ratings (1–7): enjoyment, control, readability, motion comfort, frustration, and desire to repeat the route. Rate each separately; do not collapse them into one overall score.

## Explicitly not ready for verification in this build

- Allomantic Focus slow motion: not implemented. Do not expect the world to slow down.
- Final force-distance curve, ideal maximum speed, final camera settings and ideal traversal duration: not settled.
- Final combat interactions: outside this pass.
