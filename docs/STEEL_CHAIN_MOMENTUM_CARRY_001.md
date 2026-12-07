# Steel Chain Momentum Carry 001

## Problem
During manual Q-to-Q traversal chains, releasing Q made the player fall back into normal airborne locomotion. With movement input held, ordinary air control moved the current horizontal velocity toward the normal sprint target (7.4 m/s), which could bleed the traversal speed between pushes. With no direction input, regular air-coasting deceleration also acted. Full gravity resumed immediately between taps.

## Contract
- Only deliberate release of an active Q Steelpush starts the grace window.
- Grace duration: 0.55 seconds, while airborne.
- WASD may steer the horizontal direction while preserving horizontal-speed magnitude.
- No directional input means coast, not air braking, during grace.
- Existing reduced falling gravity remains active during grace; the window creates no force, upward impulse, or velocity assignment.
- Landing clears the window. Target invalidation, range exit, failed force resolution, and Allomancy cancellation do not start it.
- Each new Q press still selects one fixed target. No automatic retargeting occurs while held.
- Coin Jump, Iron, shared force (1450 N × 1.40), range (35 m), and velocity ceiling (34 m/s) are unchanged.

## Validation status
Source-level checks only. Run `tests/player_core_playtest.gd` in Godot 4.7.2 and evaluate actual chain feel before considering the issue runtime-verified.
