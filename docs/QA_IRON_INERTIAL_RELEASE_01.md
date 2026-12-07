# QA — Iron inertial release 01

## Contract tested statically
- Hold E: one fixed target receives sustained Iron acceleration; player velocity is not directly replaced.
- Release E before arrival: no force, brake, snap, or re-target is applied; the current horizontal velocity is preserved.
- Release protection: for the default `0.14 s`, ordinary air movement cannot rewrite the released horizontal momentum.
- Gravity remains independent and continues to modify Y after release.
- Hold E through arrival: Iron continues pulling; physical collision with the target body resolves the impact/arrival.
- Re-press E during the release window: the new Iron action cancels the leftover release protection immediately.

## Scope
Only `iron_controller.gd` and `player_controller.gd` were changed for this pass, plus current Iron documentation. Steel, mass-chain logic, targeting, coin interaction, and trampoline logic are unchanged.

## Runtime limitation
Godot 4.7.2 is not installed in the current execution environment, so runtime execution could not be performed here.
