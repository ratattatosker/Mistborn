# Mistborn 004 — Traversal Feel Pass 09 validation

**Build:** Pass 09 — Focus Ctrl / Sight V + UAL2 Standard import workflow  
**Engine:** Godot 4.7.2-stable  
**Base:** Traversal Feel Pass 08

## Changes
- Allomantic Focus now binds to Ctrl and is hold-to-use. `MistbornAllomanticFocusController` continues to read `Input.is_action_pressed`, so release immediately requests restoration to normal world time (with the existing 0.08 s transition).
- Allomantic Sight moved from Ctrl toggle to V toggle to avoid sharing the same input.
- Runtime input setup explicitly replaces action events; stale F and Ctrl bindings are removed.
- District HUD and F3 overlay updated.
- Added `docs/UAL2_MODEL_AND_ANIMATION_IMPORT_GUIDE.md` (retirada; ver docs/UAL1_STANDARD_ANIMATION_INTEGRATION.md) for using the UAL2 Standard combined rig/model/animation GLB as a character scene, and for the alternate separate AnimationLibrary retarget workflow.
- Added manual verification checklist.

## Automated results
- Player Core: **41/41 PASS** (includes Ctrl Focus / V Sight / no-conflicting-binding assertion).
- Traversal Feel runtime: **16/16 PASS**.
- Traversal district static: **14/14 PASS**.
- Luthadel static: **16/16 PASS**.
- Godot 4.7.2 headless editor scan: exit 0, no script parse errors.
- Clean project ZIP extraction: checked after packaging.

## Not yet verified
- UAL2 real GLB has not been imported in this environment because the user's downloaded archive is not included in the project ZIP. The guide explains both integration routes, but actual clip names, bone map, rest pose, scale and facing must be checked in the user's editor.
- Actual graphical input should be confirmed once: Ctrl hold/release and V toggle. The runtime binding test verifies InputMap events, and Focus's existing runtime test verifies hold/release behavior via the action.
- Renderer dummy emits existing RID/PagedAllocator cleanup warnings during headless exit; tests still reach PASS. These warnings are not claimed fixed by this pass.

## Canonical current bindings
- Ctrl (hold): Allomantic Focus.
- V (toggle): Allomantic Sight.
- Q: Steel.
- E: Iron.
- Space: Jump / double-tap Coin Jump.
