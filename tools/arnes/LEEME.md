# Arnés de partida a ciegas

Juega Luthadel con entradas de teclado y ratón simuladas y guarda capturas, para juzgar el juego por lo que se ve. Es una herramienta, no un test: no comprueba nada.

```
GUION=guion.txt OUT=<scratchpad>/capturas xvfb-run -a -s "-screen 0 1280x720x24" \
  godot --path . -s tools/arnes/partida.gd 2>&1 | grep -E "SCRIPT ERROR|TRAZA|GUARDIA"
python3 tools/arnes/hoja.py <scratchpad>/capturas "*" <scratchpad>/hoja.png 4
```

Los guiones y las capturas van al scratchpad, nunca al repositorio.

## Órdenes del guion (una por línea; `#` comenta)

| Orden | Efecto |
|---|---|
| `wait S` | Espera S segundos. |
| `shot NOMBRE` | Captura a 640×360; a resolución completa si el nombre empieza por `F_`. |
| `burst NOMBRE N INTERVALO` | N capturas seguidas. |
| `press` / `release` / `tap ACCIÓN` | Acción de `scripts/input_setup.gd` (`tap` la pulsa 0,12 s). |
| `mouse DX DY` | Mueve la cámara (2400 px ≈ media vuelta). |
| `near_guard D` | Coloca al jugador D m en +z del guardia más cercano, sobre el suelo, mirándolo. |
| `trace S` | Durante S segundos imprime `TRAZA t ts y vy vh` (tiempo de física). |
| `slowmo X` | `Engine.time_scale = X`. |
| `tracer` | Lanza una estela de moneda delante de la cámara. |

Con `near_guard 12` y `mouse 2400 0`, la cámara mira la calle del guardia de las Fundiciones.
