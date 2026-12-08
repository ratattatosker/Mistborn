# SUPERSEDED by ALLOMANTIC_ACTION_LINE_STABILITY_02

# Allomantic Action Lines — Stabilization 01

## Goal

The active Steel/Iron/Coin action line must read as a stable physical relationship
between the Mistborn waist/center and one exact metal target. It must not visibly
shake, twist, or change thickness just because the player or camera moves.

## Rules

- Geometry remains straight between the current origin and exact target point.
- Ribbon orientation is camera-independent and temporally stable.
- Previous orientation is projected onto the new segment to avoid frame-to-frame twist.
- Width is fixed by the action-line caller; distance no longer changes thickness.
- Shader animation is restrained: slow internal energy, subtle pulse, minimal breakup.
- Clearing a line resets its orientation state.
- Allomantic Sight's separate group-line system is unchanged by this pass.

## Player-facing target

The line should look attached to the player and metal, not like a vibrating HUD marker.
The movement should come from the endpoints following the world; the line itself should
feel calm and deliberate.

## Sight group relationship
The separate Allomantic Sight line builder also avoids camera-translation-derived facing. Sight uses camera orientation for visibility of the ribbon; the action-line stabilization rules above remain focused on active Steel/Iron/Coin connections.
