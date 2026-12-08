# Mistborn (Godot 4.7.2, GDScript)

The user writes in Spanish: reply, document and name player-facing text in Spanish. Code identifiers and code comments are in English.

## Verify every change
- Run the suites listed in `README.md` (`godot --headless --path . <scene>`). Each prints `…RESULT | passed=N | failed=M`.
- Add a failing check to the nearest suite before fixing a bug (`tests/pass2x_*.gd` use `_expect(ok, "ID_name", metrics)`).
- Visual changes: render a probe with `xvfb-run -a godot --path . --rendering-driver opengl3 res://tests/<probe>.tscn`; shots land in `user://shots_*`.
- After a pass, update `PROJECT_STATE.md`, `00_LEEME_PRIMERO.md` and `CHANGELOG.md` with the counts you actually ran.

## Rules that break things when ignored
- Time: only `MistbornWorldTimeController` slows time, through named leases. Never write `Engine.time_scale`.
- Metals: only `MistbornMetalReserves` changes amounts. Extra costs go through `consume()`.
- Q/E/V/Ctrl/Tab are routed by `MistbornAllomancyRouter` (`Player/Allomancy`). Check `is_action_blocked()` before reacting to a power key.
- Sounds: emitters call `SoundBus.emit_sound()`. Listeners get only an *estimated* position.
- Target hardware is an Intel HD 620: no real-time lights per prop, no per-frame group scans, cache what runs every frame.
- Any node you create must be added to the tree or freed. `pass18_city_playtest` fails on orphan nodes.
- Mistborn canon matters to the user. Mark gameplay aids that are not canon (e.g. Allomantic Focus) as such in docs.

## Where things are
- `scripts/` gameplay; `scripts/metals/` metals, vitals, flasks; `scripts/perception/` Tin, listening, sound bus; `scripts/ai/` guards; `scripts/city/` Luthadel generator.
- Architecture: `docs/ARCHITECTURE.md`. Terms: `docs/GLOSSARY.md`. Decisions: `docs/adr/`.
- `docs/historico/` is history. Do not treat it as the current contract.
