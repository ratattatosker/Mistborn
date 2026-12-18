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
| `burn METAL` | Empieza a quemar ese metal (`tin`, `steel`…). |
| `behind_guard D` | A D m del guardia más cercano, en el suelo, con un muro entre ambos. |
| `tp X Y Z LX LY LZ` | Pone al jugador en X,Y,Z mirando al punto LX,LY,LZ. |
| `aim` | Gira la cámara hasta centrar al guardia más cercano (aunque esté tras un muro). |
| `hold_guard S` | El guardia más cercano se queda quieto S segundos. |
| `provoke N` | Los N guardias más cercanos entran en combate contigo. |
| `put_guard M` | Lleva al guardia M m más allá del muro que mira la cámara y lo congela (para fotografiarlo). |
| `tin` | Imprime el estado del Estaño respecto al guardia más cercano. |
| `show NODO 0\|1` | Muestra u oculta un nodo por nombre (p. ej. `Painterly`, `InkOutline`, `PaintStrokes` para comparar). |
| `fps S ETIQUETA` | Media de fotogramas por segundo durante S segundos. |

Con `near_guard 12` y `mouse 2400 0`, la cámara mira la calle del guardia de las Fundiciones.

Medir rendimiento: `env PROPIEDAD 0|1` cambia un ajuste del Environment (por ejemplo `glow_enabled`), e `info ETIQUETA` imprime triángulos, llamadas de dibujo, objetos y los milisegundos de proceso y de física del último fotograma. Con `fps S ETIQUETA` y `show NODO 0|1` se aísla el coste de cada pase (Painterly, InkOutline, PaintStrokes, MistVolume, LampHalos, CityMeshes).
