# Renderer toggle — F8

## Why it restarts

Godot selects the rendering method during engine initialization. A running instance cannot replace its active renderer in-place. F8 therefore launches a second instance of the same Godot executable with the alternate `--rendering-method` option, then exits the old instance after successful process creation.

## Controls

- `F8`: alternate between `forward_plus` and `gl_compatibility`.
- `F3`: open the performance panel to read the **actual** active renderer and rendering driver.

## Important behavior

- Switching resets the current run/scene to the project's main scene. It does not preserve player position or temporary trial state.
- On the first launch, the actual active renderer is saved in `user://renderer_preference.cfg` (this accounts for automatic fallback). After a hotkey switch, the requested choice is saved and used for subsequent toggles.
- If Forward+ is requested but unsupported by the current driver, Godot may fall back to Compatibility. The performance panel reports the renderer actually active, not merely the requested one.
- The feature is intended for desktop builds and editor-launched desktop projects. The new instance is created with `OS.create_instance()`; if process creation fails, the current game remains open and logs an error.
- When launched from the editor, the switch starts a new game process using the same Godot executable and an explicit `--path` to the current project. It does not change the renderer used by the editor itself.
- When launched from an exported desktop build, the switch starts the same executable without an editor-only `--path` argument.

## Test

Run the helper/input checks:

```sh
godot --headless --path . --script res://tests/renderer_switch_playtest.gd
```

Run the actual child-process launch probe:

```sh
godot --headless --path . --script res://tests/renderer_switch_process_playtest.gd
```

The first test validates renderer selection, F8 binding, launch arguments and path preservation. The second launches a second Godot process in headless mode, requests Compatibility and verifies that the child actually starts with `gl_compatibility`.
