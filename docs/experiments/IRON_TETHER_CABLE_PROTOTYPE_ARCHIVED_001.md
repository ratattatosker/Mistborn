# Iron Tether Cable Prototype — archived experiment

**Status:** archived; not an active gameplay mode.

The previous Traversal Feel Pass 02 tested a cable-like Iron model that captured a length on press and only applied tension after the player moved beyond that length. The full pre-consolidation controller snapshot (`iron_controller_with_tether_ab.gd.txt`) was removed in Pass 22; it remains in the git history (commit 09d7419, `docs/experiments/`).

The project now uses one active Iron model: continuous radial attraction. The tether is not exposed through the Input Map or Inspector and cannot be toggled during play. It may be revisited only as a separate, clearly non-canonical game-feel experiment if later playtests reveal a compelling reason.

The archived prototype should not be copied over the active controller. It predates the current diagnostics and radial-direction resolver.
