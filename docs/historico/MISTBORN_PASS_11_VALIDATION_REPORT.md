# Mistborn 004 — Pass 11 Validation Report

## Scope
Adds F8 renderer switching between Godot Forward+ and Compatibility by launching a new game instance with `--rendering-method`. The active renderer cannot be replaced inside the already initialized engine process.

## Results

| Test | Result |
|---|---:|
| Godot 4.7.2 editor scan | PASS |
| Player Core | 43/43 PASS |
| Traversal Feel | 22/22 PASS |
| District static | 15/15 PASS |
| Luthadel static | 16/16 PASS |
| Renderer hotkey/helper | 12/12 PASS |
| Child-process renderer launch | PASS (actual `gl_compatibility` active in child) |
| Project path containing spaces | PASS |

## Implementation
- F8 invokes `OS.create_instance()` using the current Godot executable.
- Editor-launched projects pass `--path` to the current project; exported desktop builds do not.
- New process receives exactly one `--rendering-method` option.
- First launch stores the renderer actually active (including fallback); subsequent F8 presses retain the requested choice in `user://renderer_preference.cfg`.
- F3's performance panel displays the actual renderer and driver, including fallback.
- The old process exits only after the new process starts successfully. On launch failure, the old game remains open.

## Limitations
- The switch restarts the running game and returns to the main scene; it does not preserve current player position or temporary trial state.
- It does not change the renderer of the Godot editor itself. It changes the renderer of the game process.
- Actual visible F8 input is not automated in headless tests; the binding, argument construction, child launch and renderer selection were tested separately.
- Headless dummy rendering still reports the project's known RID/resource cleanup warnings at shutdown.
