# Playtest Verification — Pass 07

## A. Orientation and locomotion
1. In the district spawn, hold W for 3 seconds without moving the mouse. The character should move along camera forward and keep its camera-facing heading while grounded.
2. Test S, A and D. On the ground, A/D should strafe while the avatar keeps the camera heading; this deliberately avoids turn-to-move yaw on every lateral input. The camera must not auto-yaw.
3. Rotate the camera 90° and repeat W/A/D. Movement and grounded facing must remain camera-relative.
4. Jump or start an allomantic flight: while airborne, the visual may turn toward its actual travel vector.
5. Verify the model front. `Model Forward Offset Degrees` is adjustable on Visual and defaults to 180° as a provisional correction for the reported backward-facing model. Verify from all four directions; set it to 0° if the supplied GLB already faces Godot -Z.

## B. Image quality and performance
1. The district starts at 0.50 3D render scale as a compromise for low-end integrated graphics.
2. Press F7 to cycle 0.55 -> 0.60 -> 0.45 -> 0.50. F3 shows current scale and FPS.
3. Compare the same view and record FPS at each scale. Use 0.50 if performance remains above the target; use 0.55 only if the integrated GPU has spare time; return to 0.45 if frame time rises too far.
4. At 1280x720, 0.45 renders the 3D buffer at approximately 576x324; 0.50 at 640x360; 0.55 at 704x396. The 2D interface remains full resolution.
4. UI remains at native viewport resolution. Only 3D uses scaled resolution.

## C. Allomancy and Focus
- Q: hold Steel.
- E: hold Iron.
- Ctrl (hold): Allomantic Focus; release to restore world time.
- V: toggle Allomantic Sight (up to eight lines; lines are thicker in this build for low-resolution readability).
- Ctrl: hold Allomantic Focus; release to return to normal world time. The HUD also prints this binding at spawn.
- Space twice: Coin Jump.
- Check that the district has more roof anchors and Sight can display additional candidates.

## D. Character asset
- The shared development ZIP intentionally does not include the user's GLB/FBX. The UAL2 pack is animation content and complements UAL1; it is not a substitute for a skinned player mesh by itself.
- UAL2 Standard does not provide the full base Idle/Walk/Run set according to the inspected clip inventory; the bridge now avoids fuzzy matches and uses procedural fallback for missing locomotion.
- Use the non-`_RM` export when the CharacterBody3D controls movement.
- For final animation validation, provide the exact current project ZIP plus `character.glb` and the UAL2 Standard GLB used in the project.
