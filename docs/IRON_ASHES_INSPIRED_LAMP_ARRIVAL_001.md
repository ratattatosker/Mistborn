> **EXPERIMENTO OPCIONAL — NO ES EL COMPORTAMIENTO PREDETERMINADO.** Desde Traversal Feel Pass 03, la guía automática de llegada a farolas está desactivada en el Inspector. El modo activo por defecto utiliza únicamente atracción radial continua, inercia, gravedad y colisiones físicas. Este documento conserva el diseño de la asistencia para pruebas comparativas o accesibilidad futura.

# Iron — Ashes-inspired Landing and Perch Arrival 001

## Goal
Make pulling to tall street-lamp tips and sufficiently broad metal anchors end in a usable physical perch, instead of snapping the player to an arbitrary point. The public Ashes Project material establishes allomantic traversal as a core prototype goal, but does not publish the original arrival implementation; this pass recreates the observable player-facing intent in the current Godot prototype rather than claiming to copy proprietary source code.

## Runtime behavior
- Iron still acquires one target on the first E press and does not retarget until release.
- Tall lamps and other stable, broad metal target shapes can be marked mountable. The world builder enables this only for targets with a usable horizontal footprint; narrow rails, coins and characters remain non-mountable.
- Ordinary pull remains force-based until the player enters the mountable target's local arrival envelope. The envelope spans the lamp from near ground level to above the perch, so a player pulling from beneath it can clear the pole before colliding with it.
- If the player is below the lamp top, arrival uses two waypoints: rise around the outer edge and above the pole/head, then move inward/down across the top surface.
- If the player is already at or above top height, the guidance goes directly to the surface.
- Guidance uses a capped desired velocity and bounded correction so approach speed decreases near the surface; it does not teleport the player's transform.
- The mount completes only after Godot's real collision reports the support surface, horizontal error is small, and residual speed is low. If E remains held, the player stays supported on the perch; releasing E returns control to ordinary grounded movement.
- The player root is at the feet; the capsule is offset upward by half height in the scene. Therefore the stand goal targets the physical top surface with a tiny downward bias for collision resolution, not half a capsule above it.
- Releasing E during arrival cancels the guidance and preserves the normal release-momentum behavior.

## QA
Added deterministic tests for the capture envelope, clearance waypoint, terminal guidance math, and broad-anchor versus narrow-rail eligibility. The project's runtime playtest scene should be run with Godot 4.7.2 to validate the actual collision/landing sequence. Godot is not available in the authoring container, so a real engine run cannot be claimed here.
