> **Vigencia (2026-12-08): HISTÓRICO.** Aunque abajo diga «actual», «current» o «fuente de verdad», este documento ya no describe la build. Lo vigente está en `CURRENT_DOCUMENTATION_INDEX.md`.

> **Nota V0.4:** este documento conserva el historial/diseño previo. Para el comportamiento actual de runtime, la fuente de verdad es `docs/historico/TRAVERSAL_CORE_RESET_V004.md`.

# Iron — Contextual Travel / Arrival Contract

Iron has two legitimate traversal intentions.

## INERTIAL_YANK
A deliberate tap produces a short, strong pull and then releases the force. Existing momentum and gravity continue the trajectory. This is the preferred behavior for aerial traversal and crossing space.

## ARRIVAL
When the selected metal is a standable destination and the player's current movement indicates an intention to reach it, Iron keeps attracting toward the target's physical stand point. It does not snap or brake at the target; the stand surface and gravity finish the landing.

## Context rules
- Standable targets can become arrival destinations.
- On ground, a standable target within the arrival envelope is treated as a direct destination.
- In air, arrival requires existing horizontal movement generally pointing toward the stand point.
- Non-standable targets remain inertial-yank targets.
- Changing target while holding Iron never grants a fresh inertial yank automatically.
- Releasing Iron ends both modes.
- Coins retain their dedicated pickup behavior.

The goal is for the player to infer the difference from context and trajectory, not from a manual mode switch.
