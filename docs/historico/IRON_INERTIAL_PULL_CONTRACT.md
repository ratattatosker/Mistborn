> **Vigencia (2026-12-08): HISTÓRICO.** Aunque abajo diga «actual», «current» o «fuente de verdad», este documento ya no describe la build. Lo vigente está en `CURRENT_DOCUMENTATION_INDEX.md`.

# SUPERSEDED — Iron Fixed-Vector Propulsor Contract

This contract was superseded by `IRON_ASHES_INSPIRED_TRAVERSAL_001.md`. The current Iron implementation uses continuous force toward a fixed selected anchor, active gravity, and preserved momentum; it no longer locks the player to a straight vector.

---

# Iron — Fixed-Vector Propulsor Contract (CURRENT)

## Player-facing goal
Iron is a direct fixed-vector propulsion tool. On the first valid E press, the game captures one vector from the player's allomantic origin to the selected metal target. While E remains held, the player travels on that fixed line; the target is not chased by continuously recomputing the direction.

## Explicit rules
- The first valid E press fixes one target and one propulsion direction.
- The propulsion direction is captured once from player origin toward the selected metal point.
- While E is held, Iron owns the player's propulsion vector: ordinary WASD air/ground steering cannot bend it and gravity cannot curve it.
- Existing velocity is projected onto the propulsion line; backward/perpendicular momentum is removed so the travel becomes immediately straight.
- Iron then accelerates the player along that fixed vector up to the shared traversal speed limit.
- Holding E continues that straight propulsion. If the player reaches the target, normal collision resolves the arrival; Iron continues pressing into it while held.
- Releasing E stops the Iron force immediately and preserves the exact velocity reached at release. No brake, snap, retarget, or automatic reorientation is applied.
- A short release-protection window remains after release so ordinary air control does not immediately rewrite the carried horizontal momentum.
- Re-pressing E acquires a fresh target and a fresh fixed propulsion vector.

## Important distinction
The target may move while the interaction is active, but the player's propulsion line does not update to follow that movement. The line is a gameplay vector, not a homing trajectory.

## Final traversal rule
While E is held and the selected interaction resolves to the player, Iron takes ownership of the full player trajectory from the first input frame: no ordinary steering or gravity curves the active propulsion line.
