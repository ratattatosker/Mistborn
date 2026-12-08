# Mistborn 004 — Pass 12 Validation Report

**Build:** Allomantic Focus Hard Pause + Aim Latch  
**Engine:** Godot 4.7.2  
**Project renderer:** Forward+  
**Headless test renderer:** Compatibility (the Xvfb test environment does not expose a Vulkan surface extension)

## Automated results

| Suite | Result |
|---|---:|
| Player Core | 44/44 PASS |
| Traversal Feel | 22/22 PASS |
| Traversal district static | 15/15 PASS |
| Luthadel expansion static | 16/16 PASS |
| Godot editor import/parse scan | PASS |

## Focus-specific coverage

- Holding Ctrl hard-pauses the world manager at `0.0` without changing `Engine.time_scale`.
- Player world position and translation/fall remain frozen while Focus is held.
- Camera look, player facing response, UI and targeting continue to process.
- The player's pre-Focus 3D velocity is restored on Ctrl release; falling resumes from the frozen position.
- Registered coin rigid bodies freeze and later restore linear/angular velocity.
- Coin gameplay tick also stops while frozen: projectile lifetime, collision queries and pickup-lock timer do not advance.
- Q/E may be held during Focus to preview and latch a candidate. Force is suspended while paused; on Ctrl release, the held power begins on the first resumed physics tick using the same still-valid preview target.
- Focus does not adjust gravity, air steering, acceleration, speed or add any impulse.
- The player animation player is paused at its current frame and resumes on release when the external character has an AnimationPlayer.

## Important limit

The current traversal district has static buildings/anchors and registered coin actors. There are no combat NPCs or moving enemies in the build. Future NPCs, enemies, projectiles and dynamic props must register with `MistbornWorldTimeController` and pause their own AI, animation, timers and movement; group membership alone does not freeze a CharacterBody's custom script.

## Runtime environment note

Automated runtime tests were launched headless through Godot 4.7.2 with `gl_compatibility`, because the available virtual display lacks `VK_KHR_surface`. This validates GDScript/runtime behavior in the test scenes but does not validate Forward+ rendering on the target Intel HD 620 hardware. The project still requests Forward+ and retains F8 renderer switching.

## Warnings

The headless dummy renderer continues to report RID/resource cleanup warnings at shutdown. These warnings occur after successful test completion and are not counted as test failures; clean renderer shutdown remains technical debt.
