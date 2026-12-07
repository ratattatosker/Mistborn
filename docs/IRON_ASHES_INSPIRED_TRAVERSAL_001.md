# Iron Traversal — Ashes-inspired Feel Pass 001

## Intent
Replace the fixed-vector rocket behavior with continuous Allomantic attraction inspired by the early traversal prototype described by Mistborn: Ashes Project. This is a gameplay adaptation, not copied proprietary source code.

## Behavior
- The target is acquired once when E is first pressed and remains locked until E is released.
- The pull direction is recalculated from the player's current Allomantic origin to the selected metal point every physics frame.
- Iron applies force/acceleration; it does not replace velocity or discard perpendicular momentum.
- Gravity remains active while Iron is held.
- Existing momentum plus attraction plus gravity naturally create a curved airborne path.
- WASD retains the existing modest allomantic air-steering behavior while Iron is held.
- Releasing E cuts the force immediately and preserves the current velocity; the short release lock prevents ordinary air control from instantly rewriting horizontal momentum.
- The existing binary mass/blocking model remains authoritative: a light, unblocked target moves; a heavy or blocked target transfers the response to the player.
- The upper-cone quadratic assist remains a scalar force bonus only; it does not select targets or lock the travel direction.
- Lamp arrival has a dedicated two-stage terminal assist: clear the pole/head from the side, then settle onto the physical top surface. It ends only on verified collider support; it does not teleport the player.

## Removed feel
Iron is no longer a fixed-vector propulsor. It must not project velocity onto a locked line, suppress gravity, or behave like a homing/teleport move.

## Runtime QA still required
Open the project in Godot 4.7.2 and test lateral pulls, pulls from below, releasing before arrival, holding until collision, light coins, and mountable lamp tops.
