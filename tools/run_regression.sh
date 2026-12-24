#!/usr/bin/env bash
# Runs every automated Godot suite headless and prints one PASS/FAIL line per suite.
#   tools/run_regression.sh [godot-binary]      (or set GODOT; default: godot in PATH)
# Logs go to $LOG_DIR (default: a new temp dir). Exit code 0 only if every suite passes.
# A suite fails if Godot exits non-zero or its log contains a script/parse error.
# This list is the regression the docs refer to: add new suites here.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
GODOT="${1:-${GODOT:-godot}}"
LOG_DIR="${LOG_DIR:-$(mktemp -d)}"
mkdir -p "$LOG_DIR" || exit 1
SCENE_SUITES=(
	tests/pass25_feedback_playtest
	tests/city_small_jumps_playtest
	tests/bible_steel_iron_playtest
	tests/bible_pewter_tin_playtest
	tests/tutorial_playtest
	tests/pass22_movement_playtest
	scenes/player_core_playtest
	tests/traversal_feel_pass_playtest
	tests/pass17_systems_playtest
	tests/pass18_city_playtest
	tests/pass19_pewter_playtest
	tests/pass20_systems_playtest
	tests/pass20_city_playtest
	tests/pass21_guards_playtest
	tests/pass21_city_guards
	tests/luthadel_playtest
	tests/guard_metal_playtest
	tests/combat_playtest
	tests/jobs_playtest
	tests/keep_playtest
	tests/gravity_numbers_playtest
)
# SceneTree scripts, run with -s.
SCRIPT_SUITES=(
	tests/renderer_switch_playtest
	tests/renderer_switch_process_playtest
)
failed=0
run() {
	local name="$1"; shift
	local log="$LOG_DIR/$name.log"
	local start=$SECONDS
	timeout 900 "$GODOT" --headless --path "$ROOT" "$@" > "$log" 2>&1
	local rc=$?
	if [ $rc -ne 0 ] || grep -qE "SCRIPT ERROR|Parse Error" "$log"; then
		echo "FAIL $name (exit $rc, $((SECONDS - start)) s, log $log)"
		failed=$((failed + 1))
	else
		echo "PASS $name ($((SECONDS - start)) s)"
	fi
}
for s in "${SCENE_SUITES[@]}"; do run "$(basename "$s")" "res://$s.tscn"; done
for s in "${SCRIPT_SUITES[@]}"; do run "$(basename "$s")" -s "res://$s.gd"; done
echo "REGRESSION failed=$failed of $(( ${#SCENE_SUITES[@]} + ${#SCRIPT_SUITES[@]} )) · logs $LOG_DIR"
[ $failed -eq 0 ]
