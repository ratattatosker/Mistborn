# Mistborn 004 — Traversal Feel Pass 07 Validation Report

## Scope

This pass responds to feedback about the avatar turning during WASD, the blurry 3D image, reduced Allomantic Sight readability, the unclear Focus binding, and the incomplete UAL2 animation setup.

## Changes

- Grounded WASD is camera-relative strafing. W/S move along camera heading; A/D strafe while the avatar retains camera heading. Airborne facing can follow actual velocity.
- Visual facing continues to use world-space yaw, avoiding double application of the district's inherited 180-degree player yaw.
- `Model Forward Offset Degrees` is editable through the Visual Inspector property setter.
- `Visual` can accept a separate `AnimationLibrary` resource, attach it to the character's `AnimationPlayer` under `UAL2_Standard`, and normalize the AnimationPlayer root to the character instance.
- UAL2 clip names continue to be matched exactly; `_RM` root-motion clips remain excluded for CharacterBody3D-driven movement.
- 3D render scale default is 0.45; F7 cycles 0.50, 0.55, 0.45. The 2D UI remains at native resolution.
- Allomantic Sight budget is six lines, with thicker/brighter line profiles for low-resolution rendering.
- District HUD explicitly shows `F (hold) = Allomantic Focus` and `Ctrl = Sight`.

## Automated validation

| Suite | Result |
|---|---:|
| Player Core runtime | 39/39 PASS |
| Traversal Feel runtime | 16/16 PASS |
| Traversal district static | 14/14 PASS |
| Luthadel expansion static | 16/16 PASS |
| Luthadel runtime smoke | PASS |
| Editor parse/import scan | PASS, no script parse errors |
| Clean extracted ZIP | Pending final packaging check |

Player Core includes new checks for camera-relative strafe facing and for attaching an external `AnimationLibrary` resource. The AnimationLibrary test uses a synthetic clip; it does not certify the user's actual UAL2 skeleton tracks.

## Important limitations

- The Pass 06 base ZIP does not contain the user's character GLB or UAL2 Standard GLB. The project exposes the `External Animation Library` field and documents Godot's humanoid retarget workflow, but the actual UAL2 clips, bone map, skeleton compatibility, model forward axis and animation playback must be validated with the user's exact assets.
- The current project uses the GL Compatibility renderer. Godot's documented FSR 1 upscaler is only effective in Forward+; in Compatibility it falls back to bilinear scaling. The 0.45/0.50/0.55 presets therefore trade image sharpness against integrated-GPU performance.
- The archive has not been benchmarked on the user's Intel i3-7100U. Headless software-renderer FPS is not representative of that machine.
- Existing headless renderer cleanup emits dummy RID leak warnings at shutdown. They do not change the PASS results but should be revisited with a graphical renderer.

## Required manual checks

1. Hold W without touching the mouse: grounded avatar must keep camera heading and move forward.
2. Hold A and D: avatar should strafe without turning to face the lateral vector.
3. Jump and apply Steel/Iron: airborne visual may face the travel vector; verify it does not oscillate.
4. Press F7 and compare clarity/FPS at 0.45, 0.50, 0.55. Start with 0.45 on Intel HD integrated graphics.
5. Toggle Ctrl Sight: verify six lines are present where valid targets exist and remain legible.
6. Hold F: Focus activates; release F to restore normal world time.
7. Assign the actual UAL2 `AnimationLibrary` in Visual Inspector after import/retarget, and verify clip output.
8. If the real character still faces backwards, inspect the GLB's forward axis and adjust `Model Forward Offset Degrees`; do not assume every mesh uses the same axis.

## Asset request for full animation validation

To finish UAL2 integration, the next working copy must include the exact current project ZIP, the skinned character GLB, and the UAL2 Standard animation GLB imported as AnimationLibrary (plus import settings/retargeted resource if already configured).
