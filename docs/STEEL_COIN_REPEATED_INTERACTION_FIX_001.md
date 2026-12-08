> **Vigencia (2026-12-08): HISTÓRICO.** Aunque abajo diga «actual», «current» o «fuente de verdad», este documento ya no describe la build. Lo vigente está en `CURRENT_DOCUMENTATION_INDEX.md`.

> **Histórico supersedido (2026-10-08).** Esta versión describe la implementación de dos impulsos discretos. El comportamiento vigente es el Steelpush sostenido por frame documentado en `STEEL_COIN_SUSTAINED_PUSHPULL_001.md`; no usar esta ficha como contrato actual.

# Steel + Coin — repeated interaction and mass-response fix 001

Date: 2026-10-08

## Root cause

The special coin is spawned around the player's chest, then the initial Steel response pushes it downward. The shared directional-support probe extends up to `BLOCKING_CHAIN_PROBE_DISTANCE` (2.0 m). At low altitude, that probe could see the floor before the coin had physically contacted it, count the floor as effective support mass, and send the first response to the player prematurely. The coin's pending ground-contact response could then add another upward impulse. This made the first Coin Jump excessively strong and could move the player out of the shared 35 m radius before a later coin reached the ground.

## Fix

- The initial airborne impulse call now excludes support mass, so the light coin receives the strictly downward response.
- The ground-contact call retains the normal support-mass resolver. Only after the coin has physically hit the floor does the player receive the complementary upward impulse.
- The generic continuous Steel/Iron interaction is unchanged; the support-mass override exists only on the one-shot impulse API and defaults to the previous behavior for every other caller.
- There is no one-Coin-Jump limit: every new `Space + Space` sequence can create a new coin. The shared 35 m range still applies when the coin's ground response is resolved, so starting another interaction very high above the floor can still fail if the player has moved farther than 35 m from the coin at impact. This is the intended range rule, not a separate Coin Jump power limit.

## Power values in this build

- Shared range: `35.0 m`.
- Shared base force: `1450 N`.
- `HERO_STRENGTH`: `1.20`.
- Global traversal speed ceiling: `34 m/s`.
- Discrete impulse duration: `0.78 s`.
- Coin rigid-body mass: `0.03 kg`.
- Target-response acceleration cap: `80 m/s²`.

Steel, Iron, and Coin Jump share the force authority, range model, strength scalar, and binary mass/support resolver. They do **not** have identical resulting motion: normal Steel applies sustained force while held; Coin Jump applies a downward impulse to the light coin and, on confirmed floor contact, a separate upward impulse to the player. Distance, target mass, and actual support state therefore change the result without introducing a separate Coin Jump power multiplier.

## Validation status

Static checks verify the airborne launch explicitly omits support mass, the ground-contact path retains it, continuous Steel/Iron still use the original support resolver, and shared constants were not changed. Godot runtime/gameplay testing is still required; the executable is not available in this audit environment.
