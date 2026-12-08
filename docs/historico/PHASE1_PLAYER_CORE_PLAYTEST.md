# PHASE 1 — PLAYER CORE PLAYTEST

## Test area

Use the existing Luthadel street scene. Do not judge this phase by the allomantic effects yet.

## Sequence

1. Stand still for 5 seconds.
2. Walk forward, then turn 90°.
3. Accelerate into sprint.
4. Release sprint while continuing forward.
5. Stop completely.
6. Jump while walking.
7. Jump just before leaving an edge.
8. Run toward an obstacle and change direction.
9. Move the mouse for a direction change, then stop moving the mouse and continue running.
10. Repeat the route several times.

## Acceptance questions

- Does walking feel grounded?
- Does sprint feel like an increase in momentum, not a toggle teleport in speed?
- Does the character face travel rather than fight it?
- Does the camera remain comfortable?
- Does the camera gently help behind the character after the player stops moving the mouse?
- Does FOV communicate speed without becoming distracting?
- Do walk/run clips look like the feet belong to the displacement speed?
- Does jump feel powerful but not abnormally high?
- Does coyote time make missed edges forgiving without feeling automatic?
- Does the player recover from small mistakes naturally?

**Phase 1 passes only when the answer is consistently yes.**

### Steel + Coin special interaction contract

- `Space + Space` is the only player-facing sequence for the special Steel+Coin interaction.
- First Space performs the ordinary jump.
- Second Space during the follow-up window creates the coin and immediately executes one Steelpush.
- The coin reaction is strictly downward; the player reaction is upward.
- No floor contact gate is required for the player reaction.
- `Q` is not required and holding/releasing the second `Space` does not sustain/cancel the interaction.
