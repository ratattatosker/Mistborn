# MISTBORN — PLAYTEST RUNTIME / AI HARNESS
## V1.2

## Purpose

This is development-only infrastructure. It exists because the project cannot assume that a human director is
always available to sit at the PC and execute every regression test.

The harness has two layers:

1. **Deterministic Player Core playtest** — runs a fixed sequence inside the real Godot runtime and produces a JSON report.
2. **Local agent bridge** — exposes a tiny UDP protocol so an external agent/AI can control the player, inspect runtime state,
   change camera orientation, reset position, and request screenshots.

Neither layer modifies the normal game flow unless its dedicated scene is launched.

## Layer A — deterministic suite

Launch from the project root:

```text
godot --headless --path . res://scenes/player_core_playtest.tscn
```

Windows helpers:

```text
tools/run_player_core_playtest.bat
tools/run_player_core_playtest.ps1
```

The current suite covers:

- player/camera/input boot;
- walking;
- sprint;
- braking;
- facing/travel alignment;
- normal jump;
- coyote time;
- jump buffering;
- crouch geometry/state;
- sprint FOV response.

The suite writes:

`user://mistborn_playtests/player_core_latest.json`

It also prints the complete report to stdout for CI or external log capture.

## Layer B — agent runtime

Launch:

```text
godot --path . res://scenes/agent_runtime.tscn
```

or use:

```text
tools/run_agent_runtime.bat
tools/run_agent_runtime.ps1
```

The bridge listens on `127.0.0.1:39123` and returns snapshots to the source client port.

The dependency-free helper is:

```text
tools/mistborn_agent_client.py
```

Examples:

```text
python tools/mistborn_agent_client.py snapshot
python tools/mistborn_agent_client.py input --y -1 --sprint
python tools/mistborn_agent_client.py jump
python tools/mistborn_agent_client.py look --yaw 45 --pitch -10
python tools/mistborn_agent_client.py screenshot
python tools/mistborn_agent_client.py release
```

The runtime protocol is intentionally tiny so a future AI controller can be replaced without changing gameplay code.

Supported commands:

- `input` — movement vector, sprint, crouch, Steel, Iron;
- `jump` — one-frame jump pulse;
- `look` — set camera yaw/pitch;
- `reset` — reposition and clear movement;
- `snapshot` — current player/camera telemetry;
- `screenshot` — save the current viewport to `user://mistborn_playtests/`;
- `release` — release held actions;
- `quit` — stop the runtime.

## What this does NOT prove

A machine can validate that:

- the character moves;
- acceleration/deceleration stay within expected ranges;
- jump/tolerance windows behave consistently;
- the camera responds;
- regressions occur or do not occur.

It cannot honestly declare that a traversal sequence “feels like Mistborn” from numerical state alone.
Visual/temporal evidence and later human direction are still required for `feel-validated` and `finished`.

## Design rule

The bridge is deliberately external to the ordinary main scene. No UDP socket, agent input, debug telemetry, or screenshot
logic should be active in the normal game unless a dedicated test/agent scene is launched.

## Current validation status

As of V1.2, the harness has been added and statically checked in this handoff environment. The Godot executable is not installed
in the build container, so a real engine execution of the suite has **not** been claimed. Run the suite with the project's
Godot 4.7.x installation before treating its first report as runtime evidence.

## Layer C — closed-loop autonomous playtester

`tools/autonomous_playtest.py` launches `scenes/agent_runtime.tscn` and acts as a lightweight runtime agent:

- starts the actual game runtime;
- sends movement/camera/jump/crouch commands through the local bridge;
- reads snapshots while the game is running;
- measures travel, speed, braking, jump response, camera-relative movement and crouch;
- captures screenshots at key steps when enabled;
- writes `playtest_reports/autonomous_playtest_latest.json`;
- retries only at the harness/precondition level rather than changing gameplay behaviour.

Before launching, the runner verifies that the detected engine is **Godot 4.7.x**.

This is intentionally a **closed-loop QA agent**, not a subjective director. It can establish that a runtime behaviour happened,
but it cannot certify that the movement "feels" correct or canonical without visual/human/multimodal review.

Windows launch:

```text
tools\run_autonomous_playtest.bat
```

Optional explicit Godot executable:

```text
tools\run_autonomous_playtest.bat --godot "C:\Path\To\Godot.exe"
```

The project targets the stable Godot 4.7.x line; Godot 4.7.2 is the current stable maintenance release as of August 18, 2026.


## AUTONOMOUS_02 — análisis de anomalías

El runner autónomo (`tools/autonomous_playtest.py`) analiza los snapshots después de cada escenario mediante `tools/qa_motion_analyzer.py`. Se consideran fallos deterministas:

- saltos de posición demasiado grandes o velocidades observadas imposibles;
- bloqueo de movimiento mientras el agente mantiene movimiento y el runtime reporta velocidad;
- valores no finitos (`NaN`/`Inf`);
- FOV o distancia de cámara fuera del rango operativo.

Cada ejecución guarda dos evidencias adicionales en `playtest_reports/`: una traza JSON completa y el log del proceso Godot. Estas evidencias permiten que un agente posterior revise **qué ocurrió**, aunque no permiten declarar por sí solas el `feel-validated`.
