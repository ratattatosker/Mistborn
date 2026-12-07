# Playtest verification — Pass 08

## Current controls
- `W/S`: move forward/back relative to camera heading.
- `A/D`: strafe left/right relative to camera heading. They do not turn the Player root.
- Mouse: rotate camera. Grounded visual follows the camera heading; it does not yaw from the WASD input direction.
- Airborne: visual faces actual horizontal travel direction only during an active Steel/Iron action.
- `Q`: hold Steel.
- `E`: hold Iron.
- `Ctrl` (hold): Allomantic Focus; release Ctrl to restore world time.
- `V`: toggle Allomantic Sight. Up to 8 lines in this pass.
- `Space` twice: Coin Jump.
- `F3`: debug/performance panel.
- `F5`: reset traversal start.
- `F6`: trial recorder.
- `F7`: render scale presets: 0.55 -> 0.60 -> 0.45 -> 0.50 -> repeat.

## A. Input and character heading
1. Spawn and hold W for 3 seconds without moving the mouse. The Player root yaw must remain unchanged; the visual should face camera heading.
2. Repeat with S, A and D. A/D should strafe rather than rotate the character.
3. Move the camera 90 degrees, then repeat W/A/D. The movement plane and grounded character heading should follow the camera.
4. Jump and hold no Allomancy: the visual should stay camera-facing. Start Steel or Iron in the air: the visual may face the current travel vector.
5. Check the imported model's front. `Visual > Model Forward Offset Degrees` defaults to 180° in Pass 08 as a provisional correction. If the mesh now faces away, set 0°; do not change Player or CameraRig rotation to fix a model axis.

## B. Image clarity and performance
1. Default scale is 0.50. F7 cycles 0.55, 0.60, 0.45 and 0.50.
2. At 1280x720, expected 3D render sizes are 704x396 (0.55), 768x432 (0.60), 576x324 (0.45) and 640x360 (0.50). UI remains full resolution.
3. Compare FPS and clarity in the same location at each preset. Select the highest scale that keeps frame rate acceptable on the i3-7100U integrated GPU.
4. Compatibility renderer uses bilinear upscaling. Do not switch to Forward+/FSR on this machine without a separate renderer/performance test.

## C. Allomancy and Sight
1. Check that roof anchors are more numerous than Pass 06 and that Sight can show up to eight candidates.
2. Confirm line visibility and that selecting one target does not change the action target while the key remains held.
3. Test Steel and Iron at short and long distances; check the target remains fixed until release.
4. Hold Ctrl during a coin interaction. Player and camera must remain normal speed; coin speed and gravity must be scaled. Release F and verify restoration.
5. Remember that this pass only slows currently registered world objects (coins). Moving enemies, projectiles, and other dynamic world objects must register with WorldTimeController when introduced.

## D. UAL2 asset integration (manual, asset required)
1. The handoff ZIP still does not include the user's character GLB or UAL2 Standard GLB.
2. Character skinned mesh: import as Scene and confirm a Skeleton3D.
3. UAL2 Standard: import/retarget as an AnimationLibrary to the same SkeletonProfileHumanoid. Use the non-`_RM` variant for CharacterBody3D movement.
4. Assign the imported AnimationLibrary to `Visual > External Animation Library`.
5. Confirm `ANIMATION_LIBRARY_ATTACHED` and `CHARACTER_IMPORT_OK` in the output. Check idle, locomotion, jump, fall and landing from front, side and back views.
6. If base Idle/Walk/Run clips are not present in UAL2 Standard, use a separate locomotion library or the project's procedural fallback. Do not select arbitrary first clips or fuzzy substring matches.

## E. Send back
- FPS at 0.45, 0.50, 0.55 and 0.60 (same location and camera angle).
- Whether the Player root or only the visual turns while holding W/A/D.
- Whether 180° or 0° is correct for the model forward offset.
- Character GLB and UAL2 Standard GLB (or a ZIP containing the current modified project and both assets) for exact animation retarget validation.
