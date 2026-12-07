# SUPERSEDED — Iron Upper-Cone Quadratic Propulsor 002

The scalar upper-cone bonus remains, but the fixed-vector propulsion model described below is obsolete. Current behavior is documented in `IRON_ASHES_INSPIRED_TRAVERSAL_001.md`.

---

# Iron — Upper-Cone Quadratic Propulsor 002

## Purpose
Iron keeps its fixed straight-line propulsor. The stronger quadratic boost is now
contextual: it exists only when the already-selected metal lies inside an upward
world-space cone centered on `UP`. This is a gameplay assist, not a target-selection rule.

## Shared base
Outside the upward cone, Iron uses the same shared base power authority as Steel:
`FORCE_MODEL.HERO_STRENGTH`. No additional multiplier is applied.

## Upper cone
Default half-angle: `45°`. The selected target direction is compared with `Vector3.UP`.
At the cone edge the assist factor is `0`; directly above the player it reaches `1`.
The transition is smooth inside the cone and exactly zero outside it.

## Quadratic assist
Inside the cone only:

`multiplier = 1 + boost * cone_factor * progress²`

with `boost = 1.15` by default. Therefore the strongest case (target directly above and
player near the target) reaches `2.15x` the shared Steel base force. A target below, lateral,
or outside the cone gets exactly `1.0x` base power.

## Direction and targeting
The propulsor direction remains the fixed vector captured at acquisition time. The upper
cone never retargets, rotates, homes, or changes that vector. `velocity.y` is not used.
The targeting system remains horizontal/directional as previously established.

## Gameplay result
Pulling an overhead anchor can build substantially more final speed. Releasing before
arrival preserves that straight-line momentum; once Iron is released, gravity produces the
parabolic flight arc naturally. Lateral/ground-level Iron remains at the same base power
as Steel.
