# Mistborn 004 — Pass 13 Validation Report

**Build:** Traversal Feel Pass 13 — Allomantic Focus Maneuver Assist  
**Engine:** Godot 4.7.2  
**Project renderer:** Forward+  
**Headless renderer:** Compatibility/dummy renderer; Xvfb no expone la superficie Vulkan necesaria para probar Forward+.

## Automated results

| Suite | Result |
|---|---:|
| Godot editor import/parse scan | PASS |
| Player Core runtime | **47/47 PASS** |
| Traversal Feel runtime | **22/22 PASS** |
| Traversal district static | **15/15 PASS** |
| Luthadel expansion static | **16/16 PASS** |
| Luthadel main runtime smoke | PASS — 305 batches, 517 colliders, 166 anchors, 26 generated buildings, FPS HUD present |

## Focus changes validated

- Focus is no longer a hard pause. Registered world dynamics approach `0.20×`; Player, camera, input and UI continue at `1.0×`.
- Player translation, falling, collision and jump continue during Focus.
- Downward gravity scales to `0.45×`, downward speed is capped at `8.5 m/s`, and aerial directional steering scales to `1.80×` during Focus/handoff.
- Releasing Ctrl grants a `0.55 s` descending maneuver-assist window; it remains ready while the player is still rising.
- No synthetic upward impulse, hover or global `Engine.time_scale` change is introduced.
- Existing Steel/Iron traversal descent support takes precedence (`0.24×` gravity, `7.5 m/s` fall cap).
- Q/E preview and target preparation are active during Focus; actual force starts on the first normal physics tick after release if the held action's target remains valid.
- A live Steel/Iron action is suspended on Focus entry without deleting player momentum or preserving the stale target lock. Both live Iron and live Steel have separate retarget-and-resume regression tests.
- A prepared anchor remains latched if it drifts just outside the reticle while still physically valid; it is replaced only by a new valid selection or cleared when range/LOS/action eligibility fails.
- Steel and Iron now close only their own action target. The idle controller can no longer erase the other power's active anchor during the same player physics tick. The new Steel hand-off test caught and verified this cross-controller bug.
- The regression `W + E + Ctrl` confirms that aiming with Iron does not block ordinary player movement.
- Registered coins slow continuously and do not hard-freeze.

## Remaining limitations

- Only coins are currently integrated moving gameplay actors in the test district. Static buildings and anchors do not move; future enemies, NPCs and projectiles must implement the world-time contract for AI, animation, physics and timers.
- The automated tests prove logic and regressions, not subjective traversal feel. Focus assistance, apex handling and multi-anchor chaining require keyboard/mouse playtest on the user's machine.
- Forward+ hardware behavior and FPS on the Intel HD 620 target remain unverified here. Headless tests use Compatibility/dummy rendering.
- The user's external UAL2 Standard GLB/animation library is not included in this archive, so final model rig/clip retargeting remains a local check.
- Godot's headless dummy renderer reports known RID/PagedAllocator/ObjectDB cleanup warnings after successful suite completion. These occur at shutdown; suite assertions and exit codes pass.

## Reproduction

```bash
godot --headless --path . --editor --quit
godot --headless --path . res://scenes/player_core_playtest.tscn
godot --headless --path . res://tests/traversal_feel_pass_playtest.tscn
python3 tools/test_traversal_district_static.py
python3 tools/test_luthadel_expansion_static.py
godot --headless --path . --script res://tools/test_luthadel_expansion_runtime.gd
```

Manual checklist: `docs/historico/PLAYTEST_VERIFICATION_PASS_13.md`. Current Focus contract: `docs/historico/ALLOMANTIC_FOCUS_MANEUVER_ASSIST_PASS_13.md`.
