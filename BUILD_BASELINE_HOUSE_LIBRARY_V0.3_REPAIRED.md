# Mistborn 002 — House Library v0.3 repaired base

This package intentionally excludes `libraries/`. The engine integration remains in `scripts/luthadel/house_library.gd` and `scripts/main.gd`.

Drop the persistent library at:
`res://libraries/luthadel/houses/`

The library is optional at runtime: missing metadata or missing GLB meshes do not abort scene startup; the remaining procedural city remains playable.

Typing repairs included:
- `targeting_controller.gd`: typed iterations over `Array[MistbornTargetable]`.
- `house_library.gd`: explicit `Node` typing for `pop_back()` and explicit `Vector3` typing for bounds corners.
