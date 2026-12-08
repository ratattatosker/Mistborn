# Steel + Coin — Shared Steelpush Contract 001

Date: 2026-10-09

## Rule

**Coin Jump is not a separate movement mechanic. It is the same sustained Steelpush with a different start.** Both use `MistbornTargetable.apply_allomantic_interaction()` through `MistbornSteelController._apply_sustained_steelpush()` on every physics tick.

## The only startup difference

- **Q:** acquires and fixes the selected metallic target, then applies Steel toward that target using the normal reaction direction.
- **Space×2:** the first Space press performs a normal jump. The second spawns a physical coin near the player's chest, fixes that coin as the target, and starts the same Steelpush with the player's reaction direction locked to `Vector3.UP`; therefore the force on the coin is strictly downward. No aim and no Q press are required.

## After activation: shared behavior

- Shared force authority: `MistbornAllomanticForceModel`, `HERO_STRENGTH`, force-by-distance, binary target/support mass response, target motion and 35 m range.
- The Coin Steelpush is sustained every physics tick. It has no custom `0.78 s` post-contact timer, separate jump impulse, or direct player velocity assignment.
- Both actions use the same target validation, 35 m range check, force strength, movement path, and mass/support resolver. That shared resolver respects a target's actual ground-contact report: a nearby floor is not treated as support before the body contacts it; once the coin is grounded, the normal blocker chain decides which body receives the force.
- The coin remains a real physical object. There is no teleport and no artificial upward velocity.
- A new Space×2 starts a new fixed-target action and ends the previous active Coin Steelpush, analogous to releasing Q and beginning a new Steel action. The old coin itself remains as an ordinary physical world coin.
- The active Coin Steelpush ends when its target leaves the shared usable range, becomes invalid, or its airborne coin lifecycle is cancelled. There is no additional post-contact duration limit.

## Non-negotiable regression checks

1. On spawn, the coin receives multiple downward Steel-force ticks, not a single impulse.
2. Before physical contact, the shared resolver does not count the floor as support for the falling coin.
3. After physical contact, the player receives repeated upward force ticks while the coin remains in range, including beyond the previous `0.78 s` cutoff.
4. A second Space×2 can start a new sustained interaction and supersedes the previous active Coin Steelpush without stacking two invisible push actions.
5. The shared 35 m range, base force, strength, target cap and mass rules are unchanged.

Godot runtime playtesting is still required to certify the in-game feel.


## Input gate correction — Space×2 without Q/E
The special Coin Steelpush is initiated by the second Space press itself. Its start and held-force lifecycle must not require `steel_push` (Q) or `iron_pull` (E); the normal Q/E gate remains unchanged for ordinary Steel/Iron actions. Releasing the second Space stops new force immediately while the coin retains physical momentum and gravity.
