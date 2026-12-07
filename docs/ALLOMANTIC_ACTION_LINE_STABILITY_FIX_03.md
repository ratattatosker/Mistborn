# Allomantic Action Lines — Stability Fix 03

## Goal

Active Steel/Iron/Coin lines must not visibly flicker, twist, shimmer, or change
transverse orientation because the player or camera moves.

## Implementation contract

- Active action lines use a small volumetric CylinderMesh aligned on its local Y axis.
- Line orientation is derived only from the world-space segment between origin and target.
- Camera position and camera-facing calculations do not participate.
- Width is fixed by the caller and does not scale with distance.
- The shader never animates alpha or creates dark holes.
- The shader only applies a minimal brightness pulse; geometry remains stable.
- Allomantic Sight group lines use a world-stable ribbon orientation with the same calm shader.

## Player-facing result

The Allomantic relationship should read as a straight, deliberate connection. Movement
of the endpoints is visible; the connection itself should feel physically calm rather
than like a vibrating HUD element.
