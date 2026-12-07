# Character locomotion correction

## Fixed
- Removed the 180-degree visual rotation that made the character face opposite the movement direction.
- Added skeletal AnimationPlayer clips when the external GLB/FBX contains a rig but no animation clips.
- Added Idle, Walk, Run, Jump, Fall and Land visual states.
- Walk/Run selection now uses horizontal movement speed.
- Added short animation cross-fades to avoid hard pose snapping.
- Preserved the external character boundary: no heavy mesh or textures are included in normal Mistborn ZIPs.

## Design boundary
The gameplay body remains CharacterBody3D-driven. The visual character is driven by Skeleton3D animation tracks instead of moving mesh parts with runtime transform hacks.

## Next
1. Replace the authored bridge clips with a polished animation set from a consistent humanoid source.
2. Build the AnimationTree/locomotion blend system.
3. Add high-quality airborne/landing responses for Steel, Iron and Coin Jump.
