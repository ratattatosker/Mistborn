> **Histórico supersedido (2026-10-08).** Las reglas de salto independiente, velocidad inicial y ausencia de fuerza continua ya no están vigentes. Space×2 activa una interacción Steel sostenida con la moneda; consultar `CURRENT_ALLOMANCY_SPEC.md`.

# MISTBORN — ALLOMANCY COIN JUMP FEEL PASS 03

## Decision

Coin Jump is intentionally implemented as **a strong controllable jump that simultaneously throws a coin downward**.
The player should perceive the causal sequence: coin leaves hand -> Allomantic line/readability -> Mistborn launches upward.
The implementation does not require a second continuous force system.

## Why

The previous continuous Coin Jump force model produced two bad player-facing results:
- excessive propulsion / loss of control;
- chained aerial coins that behaved like an unintended infinite flight system.

The new implementation prioritizes the Insomniac-style hero feel (immediate readable launch, preserved player ownership,
recovery and momentum) while taking Mario/Celeste's lesson that a jump must remain predictable and controllable.
Its launch magnitude is derived from the same force authority used by Steel/Iron, compressed into a short burst.

## Runtime contract

- Input is **Space + Space**: first Space is the normal jump; second Space starts the Coin Jump sequence.
- Coin Jump can start only while the player is grounded.
- Starting Coin Jump applies a strong upward jump velocity through Player Core.
- The launch magnitude is derived from the same force authority as Steel/Iron (`HERO_STRENGTH` + `HERO_BURST_DURATION`); there is no separate Coin Jump power scale.
- Existing horizontal velocity is preserved; Coin Jump does not force forward motion.
- Normal air steering remains available.
- A physical coin is thrown downward at the same time as the jump.
- The coin is ignored by the player collision while thrown so it can visually pass beneath the character.
- The coin never applies a continuous force to the player.
- The coin only becomes a grounded Coin Jump source after a valid floor contact.
- A Coin Jump cannot be triggered again while airborne.
- Steel/Iron remain separate systems and keep their shared 45 m range.

## Camera contract

Steel, Iron and Coin Jump may still drive FOV/distance presentation, but **never auto-yaw the camera toward the target**.
The player's look direction remains authoritative. Traversal camera assistance is reserved for non-Allomantic traversal
phases where it does not steal the player's view.

## QA

The deterministic suite now checks:
- strong vertical jump with preserved horizontal control;
- grounded-only Coin Jump activation;
- rejection of an aerial second Coin Jump;
- shared 45 m Allomancy range contract.


## Superseded by Shared Power Reduction 01

The current shared power authority is documented in `docs/historico/ALLOMANCY_SHARED_POWER_REDUCTION_01.md`.
Coin Jump now reads `MistbornAllomanticForceModel.hero_burst_speed()` at activation time, so its launch automatically stays synchronized with Steel/Iron.

## Regression IDs

- `ALLOMANCY_COIN_JUMP_POWER`
- `ALLOMANCY_COIN_JUMP_FLOOR_GATE`
- `ALLOMANCY_COIN_JUMP_MULTI_COIN_RANGE`
- `ALLOMANCY_COIN_JUMP_RANGE_GUARD`
- `ALLOMANCY_CAMERA_YAW_LOCK`
