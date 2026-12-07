# QA Fix 13.1 — targeting_controller action_name

## Root cause
`res://scripts/targeting_controller.gd` used `action_name` inside `_is_target_valid()` without declaring it. Godot therefore reported `action_name not declared`.

## Fix
- `_is_target_valid()` now accepts `requested_action_name: StringName = StringName("")`.
- `_collect_candidates()` passes `acquisition_action` explicitly.
- When no action is provided, `_is_target_valid()` falls back to `_get_current_allomantic_input_action()`.

## Static checks
- Python tool scripts: `compileall` PASS.
- GDScript quote-balance scan: PASS.
- Bare `action_name` use without a declaration/parameter in the inspected scripts: none found.

## Runtime limitation
Godot itself is not installed in this environment, so this is not a claim of a real engine compile/run.
