# Mistborn 004 — Pass 08 validation report

## Automated results
- Godot 4.7.2 headless editor parse/import: PASS, exit 0.
- Player Core: **40/40 PASS**.
- Traversal Feel runtime: **16/16 PASS**.
- Traversal district static tests: **14/14 PASS**.
- Luthadel expansion static tests: **16/16 PASS**.
- Luthadel runtime smoke test: PASS, exit 0.

## Key regression checks
- WASD does not rotate Player root.
- Grounded avatar follows camera heading; A/D strafes.
- Camera yaw can still rotate the grounded visual heading.
- External AnimationLibrary can attach to AnimationPlayer under a stable name.
- Model-facing correction is independent from Player/Visual yaw.
- Sight line cap is 8.
- Render scale default is 0.50, with F7 presets 0.45/0.50/0.55/0.60.

## Performance and limitations
- No new benchmark has been run on the user's i3-7100U. User's last reported result was 35 FPS on Pass 06 at 0.45; Pass 08 default 0.50 may change that.
- Compatibility renderer remains in use. Bilinear upscaling below 1.0 causes visible softness.
- The UAL2/character assets are not present in this shared project copy. Only a synthetic AnimationLibrary attachment is tested. Real bone tracks, clip mapping, skeleton retarget and model facing still require user's current project plus GLB assets.
- World Focus currently scales registered affected nodes; coins are the only registered moving objects in this district. Enemy/projectile/NPC integration is future work.
- Headless dummy renderer still reports RID/resource allocations at shutdown in the city smoke test. No test failure is caused by those shutdown warnings.

## Clean archive check
- ZIP integrity: no corrupt entries.
- Clean extraction: Godot 4.7.2 editor scan exit 0.
- Clean extraction Player Core: 40/40 PASS.
- Clean extraction Traversal Feel: 16/16 PASS.

## User asset dependency
- `assets/characters/character.glb` and the UAL2 Standard GLB are not included in the provided project snapshot. The model-facing default is provisional (180 degrees) and can be changed in the Visual Inspector. Real retargeted animation playback cannot be certified until those exact assets are supplied.
