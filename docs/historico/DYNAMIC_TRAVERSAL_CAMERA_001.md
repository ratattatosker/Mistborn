> **Vigencia (2026-12-08): HISTÓRICO.** Aunque abajo diga «actual», «current» o «fuente de verdad», este documento ya no describe la build. Lo vigente está en `CURRENT_DOCUMENTATION_INDEX.md`.

# Dynamic Traversal Camera — Current Contract (Pass 04)

## Scope

Camera/framing only. The purpose is to communicate speed and help the player read the upcoming route without steering the character, changing targeting, or taking camera control away from the player.

## Active defaults

- Base FOV: 70 degrees.
- Traversal baseline FOV: 70 degrees; merely activating Steel/Iron does not widen the lens at rest.
- High-speed target FOV: 86 degrees.
- Speed framing starts at 8 m/s and reaches its configured high-speed target at 34 m/s (`full_speed_fov_threshold`). The curve is configurable (`speed_fov_curve_power`).
- FOV uses full 3D speed, so vertical Coin Jump motion is included.
- Dynamic framing continues during airborne coasting after Q/E release while total speed remains above the start threshold. It is not dependent on the power still being held.
- Camera look-ahead follows the horizontal travel vector in player-local space. Defaults: starts at 8 m/s, reaches full blend at 28 m/s, maximum pivot offset 1.15 m, smoothing 5.5.
- Camera pivot height responds subtly to vertical ascent/descent; banking is low-amplitude and visual only.
- Manual yaw/pitch remain available. Camera follow is a soft aid after mouse inactivity, not an aiming authority.
- Playtest reset clears dynamic framing/look-ahead state. Camera code must never modify player velocity.

## Design boundaries

- Do not use power-active state alone as the FOV trigger.
- Do not snap FOV or camera distance when Q/E is released if momentum remains.
- Do not rotate the camera automatically in a way that fights player aiming.
- Do not let camera framing affect force direction, target selection, input or movement physics.

## Manual validation still required

Check stationary activation, speed build-up, high-speed coasting after release, mouse authority during turns, landing/recovery, wall occlusion, nausea/comfort and target visibility. Automated Pass 04 checks confirm the code contract but cannot establish comfort or play feel. See `docs/historico/PLAYTEST_VERIFICATION_PASS_04.md`.
