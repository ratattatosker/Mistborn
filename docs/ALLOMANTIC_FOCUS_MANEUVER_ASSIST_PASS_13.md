# Allomantic Focus — Maneuver Assist · Pass 13

**Motor:** Godot 4.7.2  
**Entrada:** mantener `Ctrl`; soltarlo libera Focus.  
**Principio:** Focus ayuda a leer, corregir y encadenar el movimiento. No congela al personaje ni detiene el mundo por completo.

## Contrato durante Focus

- El mundo dinámico registrado interpola hacia `0.20×` con una transición de `0.08 s`.
- `Engine.time_scale` se mantiene en `1.0`. Player, cámara, input y UI siguen procesándose a tiempo normal.
- El jugador conserva desplazamiento, gravedad, colisiones, salto e inercia. No se guarda/restaura la posición del Player ni se detiene su física.
- Mientras desciende y no hay una acción Steel/Iron activa, la gravedad descendente se escala a `0.45×`; el descenso se limita a `8.5 m/s`.
- La respuesta de dirección aérea se multiplica hasta `1.80×`. Sin input, Focus conserva el coasting horizontal en vez de aplicar el frenado aéreo ordinario.
- No se concede impulso ascendente, salto extra ni hover. Focus no debe levantar al personaje por sí solo.
- La ayuda específica de Steel/Iron tiene precedencia durante la acción/ventana de encadenamiento: gravedad `0.24×`, límite de caída `7.5 m/s`.

## Salida y continuidad

Al soltar Ctrl se abre una ventana de continuidad de `0.55 s` para no pasar de una maniobra asistida a una caída sin respuesta en un solo tick. Esta ventana conserva el steering mejorado y la asistencia de descenso mientras el jugador está cayendo. Si está ascendiendo, el tiempo no se consume hasta que empieza a descender. La ventana se desvanece de forma natural; no añade velocidad vertical ni reemplaza la velocidad existente.

## Interacción con Steel e Iron

- Durante Focus, Q/E permiten expresar intención y previsualizar/seleccionar un anclaje, pero no aplican fuerza.
- Al entrar en Focus se suspende una acción Steel/Iron que ya estaba activa y se libera su target lock anterior sin borrar la inercia del jugador.
- El jugador puede elegir un anclaje nuevo mientras mantiene Ctrl. Al soltar Ctrl, si Q/E continúa presionado y el objetivo sigue siendo válido, la fuerza empieza en el primer tick de simulación normal usando ese anclaje preparado.
- El anclaje preparado queda retenido si el retículo deriva ligeramente mientras el objetivo siga dentro de rango y con línea de visión válida. Un nuevo objetivo válido lo reemplaza; un objetivo físicamente inválido se descarta.
- Steel e Iron solo pueden cerrar su propio objetivo de acción. La rutina de reposo de un poder no puede cancelar el anclaje activo del otro.
- No hay retargeting automático durante una acción normal. Cada nueva adquisición corresponde a una interacción deliberada.
- Focus no debe bloquear WASD mientras E está presionado para preparar Iron. La intención de targeting y el movimiento ordinario son rutas distintas.

## Mundo dinámico

`MistbornWorldTimeController` interpola escalas no nulas para actores registrados mediante `set_world_time_scale(float)`. Las monedas permanecen en movimiento lento; sus velocidades, gravedad, damping y temporizadores siguen el delta temporal escalado. No se usa `RigidBody3D.freeze` ni se detienen sus timers por completo.

En el distrito actual, las monedas son los actores dinámicos de gameplay integrados. La ciudad, edificios y anclajes son geometría estática. Enemigos, NPC, proyectiles y props dinámicos futuros deben respetar explícitamente la escala temporal en movimiento, AI, animación, colisiones y timers. No afirmar que Focus ralentiza nodos no integrados.

## Parámetros editables en Player

| Parámetro | Valor por defecto |
|---|---:|
| `focus_air_steering_multiplier` | `1.80` |
| `focus_fall_gravity_scale` | `0.45` |
| `focus_max_fall_speed` | `8.5 m/s` |
| `focus_release_assist_duration` | `0.55 s` |
| Mundo registrado | `0.20×` |
| Transición temporal | `0.08 s` |

Los valores son un punto de partida de control, no un equilibrio final. Se deben ajustar después de probar cadenas y rutas reales con teclado y ratón.

## Cobertura automatizada añadida

- El jugador sigue desplazándose y cayendo durante Focus.
- La caída se amortigua sin hover ni impulso ascendente.
- El steering aéreo aumenta durante Focus y la ventana de salida.
- Q/E puede preparar un objetivo y ejecutar la fuerza en el primer tick tras liberar Ctrl.
- Entrar en Focus durante Iron o Steel activo libera el objetivo anterior y permite cambiar al nuevo anclaje; ambos poderes tienen pruebas independientes de suspensión, retargeting y reanudación.
- Q y E reanudan su propio anclaje preparado; el cleanup de un controlador no borra el estado del otro.
- Un pequeño desplazamiento del retículo no descarta un anclaje que siga siendo físicamente válido.
- Mantener `W + E + Ctrl` no bloquea el movimiento ordinario.
- Los actores dinámicos registrados usan tiempo escalado y no hard pause.

Automatización no sustituye la verificación subjetiva del tacto. La ventana de continuidad y los valores de ayuda necesitan playtest humano, especialmente en apex, caída rápida, cambios de cámara y cadenas de dos o más anclajes.
