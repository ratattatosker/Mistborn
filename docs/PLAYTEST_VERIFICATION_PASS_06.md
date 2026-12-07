# Playtest Verification — Pass 06

## A. Movimiento y cámara

- [ ] Ejecutar `scenes/traversal_test.tscn` con F5 / ventana independiente.
- [ ] En el spawn, mirar hacia la calle y pulsar W: el personaje debe avanzar hacia donde apunta la cámara.
- [ ] Pulsar S: debe retroceder; A/D deben ser laterales respecto a la cámara.
- [ ] Girar 180° con el ratón y repetir W/S.
- [ ] Girar/rotar al personaje mediante traversal y volver a probar W.
- [ ] Probar caminar, sprint, salto y aterrizaje con el nuevo vector de movimiento.

## B. Rendimiento

Con F3 visible, anotar los valores en los siguientes estados. Esperar unos segundos después de cargar para que compile/precaliente recursos.

| Estado | FPS | Frame ms | CPU ms | Física ms | Draw calls | Objetos |
|---|---:|---:|---:|---:|---:|---:|
| Reposo en spawn | | | | | | |
| Caminar/sprint | | | | | | |
| Vista hacia fachadas densas | | | | | | |
| Allomantic Sight activo | | | | | | |
| Steel/Iron activo | | | | | | |
| Allomantic Focus activo | | | | | | |
| Coin Jump | | | | | | |

La escala 3D actual es 0,40×. Si la imagen resulta demasiado borrosa y el FPS está holgado, cambia `Main.rendering_scale_3d` a 0,50 y repite la misma prueba. Si aún hay menos de 20 FPS, no cambies más variables: registra modelo exacto de CPU/GPU, RAM, resolución y valores F3.

## C. Allomancy / regresión funcional

- [ ] W/E/Steel/Iron no cambian el objetivo automáticamente mientras se mantiene el botón.
- [ ] Liberar Q/E finaliza la fuerza y conserva la velocidad existente.
- [ ] Sight muestra como máximo cuatro conexiones; los marcadores y la distancia son legibles.
- [ ] Sight no causa un bajón grande de FPS frente al mismo lugar con Sight apagado.
- [ ] Focus ralentiza monedas y otros cuerpos registrados, pero no el personaje/cámara.
- [ ] Coin Jump sigue creando y reutilizando monedas, con colisión válida.

## D. Reporte de resultados

Enviar:

1. FPS y F3 de los estados anteriores.
2. CPU y GPU exactas (modelo, no solo marca), RAM y resolución.
3. Si el juego se ejecutó desde Godot Editor o como ventana independiente.
4. Si W ya sigue la cámara en todas las orientaciones.
5. Qué ajuste de escala 3D se utilizó (0,40 / 0,50 / 0,60).
