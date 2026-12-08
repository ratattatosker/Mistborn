> **Vigencia (2026-12-08): HISTÓRICO.** Aunque abajo diga «actual», «current» o «fuente de verdad», este documento ya no describe la build. Lo vigente está en `CURRENT_DOCUMENTATION_INDEX.md`.

# Mistborn — Traversal Core Rebuild V0.4

## Player-facing contract

Steel, Iron and Coin Jump share one 32 m acquisition/interaction range and one radial force model. No system changes the player's final velocity directly.

- **Steel:** continuous force while held, away from the exact metal point. Existing momentum remains.
- **Iron:** fixed-vector propulsor while held; releasing preserves momentum. Tall lamp tips are mountable arrival destinations: when the straight propulsor reaches the final perch envelope, the player settles onto the physical top and Iron ends without steering/homing.
- **Coin Jump:** Shift + Space + Space throws a coin downward and then uses the exact same Steel interaction on that coin. Holding Shift keeps the force active while the coin remains within the same 32 m range; releasing Shift stops only the added force.
- **Gravity:** normal world gravity remains active during every Allomantic action.
- **Momentum:** releasing an Allomantic action never deletes velocity.
- **Air control:** during Allomancy, WASD redirects existing horizontal momentum rather than adding a second hidden propulsion source.
- **Targeting:** WASD is player intent; the selected metal determines the actual radial force direction.

## Implementation freedom

The internal code may use deterministic assistance, pooled objects, custom shaders and gameplay-facing abstractions. Those are valid only when the resulting player-facing behavior continues to read as direct Allomantic force acting on a specific piece of metal.
