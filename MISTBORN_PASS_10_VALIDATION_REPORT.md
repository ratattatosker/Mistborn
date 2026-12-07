# Mistborn 004 — Pass 10 Validation Report

## Summary

**Status:** automated Pass 10 checks green. Hardware rendering and subjective traversal feel remain unverified.

| Test | Result |
|---|---:|
| Godot 4.7.2 editor parse/import | PASS |
| Player Core runtime | 43/43 PASS |
| Traversal Feel runtime | 22/22 PASS |
| District static tests | 15/15 PASS |
| Luthadel static tests | 16/16 PASS |
| Spawn support network | PASS |
| W / Space / W+Space target ranking for both Steel/Iron | 6/6 combinations available |
| Focus world time + HUD + target lock | PASS |
| Focus descent/air steering | PASS |

## Focus measured parameters in test

- World scale: 0.20×; Engine.time_scale remains 1.0.
- Player/camera time: 1.0×.
- Focus descending gravity delta at 0.10 s: -0.53955 m/s (expected for 9.81 × 0.55 × 0.10).
- Air steering base: 9.0; Focus: 14.85 (1.65×).
- No upward impulse is introduced by Focus.
- Focus HUD visible and names `[CTRL HELD]`; hidden after release.

## Traversal intent test

The spawn contains 11 ground support plates and elevated rigging inside the 35 m acquisition envelope. Runtime target-ranking tests pass for Steel and Iron with W, Space and W+Space. For every combination the selected candidate is an actual targetable whose physical reaction direction aligns with the requested input. No automatic retargeting is introduced.

## Forward+ test limitation

`project.godot` requests Forward+. The headless/Xvfb validation host does not expose `VK_KHR_surface`, so Godot reports Vulkan initialization failure and switches to Compatibility/OpenGL. The renderer-aware code detects this and uses native 3D resolution instead of applying unsupported FSR1 scaling. This validates the fallback, not Forward+ on the user's Intel HD 620. Official Godot 4.7 requirements specify full Vulkan 1.0 support for Forward+ integrated graphics; the user's Intel graphics driver and active renderer must be checked locally.

## Remaining manual verification

- Confirm the active renderer is Forward+ in the user's editor/runtime.
- Measure FPS and clarity at 0.82; compare F7 0.70/0.78/0.86/0.94.
- Confirm Focus improves handling without making movement floaty.
- Test that the spawn supports are visually readable and not cluttered.
- Test apex transitions and chaining Steel/Iron while holding Focus.
- Test full UAL2 mannequin and clips on the user's imported assets.
- Test Focus on moving enemies/projectiles once those actors exist.

The headless renderer still reports RID/resource allocations at shutdown in dummy-renderer mode; these are not gameplay assertion failures.
