# Pass 08 — input heading, model forward, Sight and render clarity

## Changes
- Ground WASD now uses camera-relative movement and the visual faces the camera heading. A/D strafe instead of feeding a yaw turn into the character.
- Player root yaw is never changed by ordinary WASD movement. Airborne travel-facing is limited to active Steel/Iron actions.
- Imported model now sits beneath an independent `ModelFacingCorrection` node. `Model Forward Offset Degrees` defaults to 180° provisionally, matching the user's report that the mesh moves forward while showing its back. Set to 0° if the actual asset uses Godot -Z forward.
- 3D render scale default raised from 0.45 to 0.50 to reduce blur. F7 cycles 0.55 / 0.60 / 0.45 / 0.50. UI remains native resolution.
- Allomantic Sight line cap raised from 6 to 8, lines remain thicker for low-resolution readability, and simplified rooftops expose anchors more frequently (72% deterministic/randomized placement instead of 50%).
- HUD clarifies Ctrl = hold Focus; V = Sight toggle; F7 = render quality.
- UAL2 external AnimationLibrary attachment is covered by a synthetic test. Actual mesh, skeleton retarget, axis and clip playback remain unverified because the current shared project archive does not contain the user's GLB/UAL2 files.

## Technical note
Project renderer remains `gl_compatibility`. Godot's FSR upscaler is not supported by the Compatibility renderer; at scales below 1.0 the 3D image is bilinearly upscaled, which explains the blur. Switching renderers is not a safe optimization for an Intel HD 620-class integrated GPU without a separate compatibility and performance test.

## Tests run
- Player Core: 40/40 PASS.
- Traversal Feel runtime: 16/16 PASS.
- Traversal district static: 14/14 PASS.
- Luthadel expansion static: 16/16 PASS.
- Editor parse/import: exit 0.
- Luthadel runtime smoke test: exit 0; existing dummy renderer RID/resource leak warnings at shutdown remain.
