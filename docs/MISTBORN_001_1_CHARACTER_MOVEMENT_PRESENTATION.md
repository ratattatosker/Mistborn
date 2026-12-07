# Mistborn_001/1 — Character Movement Presentation

## Current presentation contract

- The current external humanoid uses a zero-degree default forward offset.
- Idle selection rejects clips named as crouch/kneel/prone, including exact-name matches.
- Walk/Run/SPRINT playback speed follows actual horizontal movement speed so feet cycle at a rate consistent with travel speed.
- Fallback locomotion clips use shorter cycles than the original bridge.

## Runtime criterion

W must make the character travel and face forward, not walk backward. A/D/S must produce corresponding travel directions after rotation. The body must remain upright unless crouch is explicitly requested.
