# V0.4 — Traversal Core Rebuild

Rebuilt Steel, Iron and Coin Jump around one shared radial force model.

- Removed traversal-specific gravity scaling.
- Removed velocity replacement, hard speed caps and fixed-distance arrival behavior.
- Steel now continuously adds force instead of requesting a speed.
- Iron uses a short yank and retains momentum after release.
- Coin Jump is now a true Steel interaction with the freshly thrown coin, sharing the exact Steel/Iron range.
- Added limited air heading assistance that preserves current speed instead of adding hidden thrust.
- Allomantic Sight metal aura remains coplanar with the rendered surface and no longer expands beyond the object.
- Locomotion animation cadence is scaled from actual movement speed.

Runtime validation in Godot 4.7 is still required.
