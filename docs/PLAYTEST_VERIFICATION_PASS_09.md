# Playtest verification — Pass 09

## Input bindings
- `Ctrl` held: Allomantic Focus. Release Ctrl to restore world time.
- `V`: toggle Allomantic Sight on/off.
- `F` no longer activates Focus.
- `Q`: Steel; `E`: Iron.

### Checks
1. Hold Ctrl for 1–2 seconds. F3 must show `focus_active=true`, world scale approaching `0.20×`, player/camera `1.00×`.
2. Release Ctrl. World scale returns to `1.00×`.
3. Press V once: Sight lines appear. Press V again: they disappear.
4. Hold Ctrl while using Q or E. Confirm the selected action target remains fixed and no retargeting occurs.
5. Press F. Confirm it does not activate Focus.

## UAL2 Standard — model and animations
Follow `docs/UAL2_MODEL_AND_ANIMATION_IMPORT_GUIDE.md`.

1. Unzip UAL2 Standard and locate `Unreal-Godot/UAL2_Standard.glb` (or the equivalent no-root-motion GLB in the package).
2. Import it as a Scene first. Confirm the scene contains a skinned MeshInstance3D, Skeleton3D and AnimationPlayer with clips.
3. Copy the combined mannequin GLB to `res://assets/characters/character.glb` if using the included mannequin as the player. Keep the no-`_RM` version.
4. Run the project. Confirm `CHARACTER_IMPORT_OK` reports the skeleton bone count and animation count.
5. Inspect and play clips in the Animation panel. The UAL2 Standard subset complements UAL1; do not assume it contains all basic idle/walk/run clips.
6. If using the clips on a separate player model, create a renamed duplicate of the same UAL2 GLB and import the duplicate as AnimationLibrary. Retarget with matching `SkeletonProfileHumanoid` BoneMaps, then assign it to `Visual > External Animation Library`.
7. Confirm the character faces forward, stands on the floor, and does not receive duplicated root motion.

## Return observations
- Whether Ctrl Focus activates only while held.
- Whether V toggles Sight reliably.
- The imported GLB path and the model/AnimationPlayer node names shown by Godot.
- Which clips are available in the Animation panel.
- Whether idle/walk/run/jump/fall/land animate correctly from front, side and rear.
- Any retarget warnings, missing tracks, bone mapping warnings, scale or forward-axis issues.
