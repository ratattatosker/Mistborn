# Performance Optimization — Pass 06

## Objetivo

Reducir la carga de renderizado y procesamiento del laboratorio `scenes/traversal_test.tscn` sin cambiar las reglas físicas de Steel, Iron, Coin Jump ni Allomantic Focus.

## Corrección de movimiento: W hacia atrás

La escena del distrito rota el personaje 180° al aparecer (`global_rotation.y = PI`). El controlador anterior calculaba el movimiento usando `CameraRig.rotation.y`, es decir, el yaw local del rig, y omitía la rotación heredada del jugador. La cámara miraba hacia un lado y el vector de movimiento se construía desde otro.

El controlador ahora calcula adelante/derecha desde `CameraRig.global_transform.basis`, proyecta ambos vectores sobre el plano horizontal y normaliza el resultado. W sigue la dirección horizontal que mira la cámara, incluso después de una rotación heredada. Se añadió la regresión `camera_relative_W_respects_inherited_yaw`.

## Optimizaciones aplicadas

1. **Eliminar el mundo duplicado.** `traversal_test.tscn` ya genera su propio distrito de 4,85 km. La instancia `Main` usa `external_world_provided = true`, de modo que no genera además la ciudad de Luthadel dentro del distrito. La escena normal `main.tscn` conserva su ciudad cuando se ejecuta sola.
2. **Perfil Performance por defecto en el laboratorio.** La generación de fachadas ordinarias utiliza geometría agrupada; las cuatro fundiciones también usan fachadas simplificadas en este perfil. Las siluetas principales, grúas, andamios, pasarelas, colisiones y objetivos de juego permanecen.
3. **Lotes espaciales.** Las fachadas se dividen en chunks de cinco estaciones (aprox. 140 m) y cada lote se coloca en el centro de su chunk. Esto permite descartar lotes lejanos sin mantener una malla que abarque cientos de metros con origen en el centro del mapa.
4. **Tres paletas de materiales por lote.** En el perfil Performance se conservan los colores de albedo por instancia y se agrupan superficies sólidas, metálicas y de vidrio. Los perfiles High/Balanced mantienen materiales separados.
5. **Descarte de visuales estáticos.** Lotes y mallas estáticas usan un rango de visibilidad de 285 m; los visuales estáticos de este laboratorio no proyectan sombras.
6. **Render scale 3D 0,40×.** Solo el búfer 3D se renderiza a menor resolución; la interfaz permanece a resolución nativa. Es el ajuste agresivo del laboratorio para equipos integrados. Puede subirse a 0,50–0,60 en `Main.rendering_scale_3d` si el rendimiento sobra y se prefiere nitidez.
7. **Iluminación simplificada.** Se desactivan sombras de luces direccionales/visuales estáticos en el distrito de pruebas.
8. **Minimapa omitido en el distrito de prueba.** La capa estaba dibujando un mapa de la ciudad de producción que no corresponde al distrito grande. `Main.enable_minimap` sigue activo por defecto en `main.tscn`.
9. **Sight reutiliza su caché.** Las previsualizaciones reutilizan los objetivos que la actualización de líneas ya clasificó y comprobó por oclusión. Se eliminaron raycasts duplicados por frame y se añadieron salidas tempranas cuando el estado visual de un objetivo no cambia.
10. **HUD de rendimiento.** F3 muestra FPS, frame ms, CPU, física, draw calls, objetos y escala 3D.

## Medición reproducible

Medición con Godot 4.7.2, Xvfb y renderer Mesa `llvmpipe` por software; 90 frames de calentamiento y 30 de muestreo. No representa el rendimiento de la GPU del usuario.

| Métrica | Primera medición Pass 05 | Pass 06 |
|---|---:|---:|
| Nodos en escena | 17.679 | 4.005 |
| Draw calls | 588 | 119 |
| Memoria de vídeo del monitor | 96,98 MB | 24,95 MB |
| Mesh/objetos renderizados del monitor | 2.009 | 821 |
| FPS promedio de la prueba por software | medición inicial no estable | 28,0 |

Con Allomantic Sight activo, la misma prueba por software promedió 28,0 FPS, 119 draw calls y 821 objetos renderizados. La escala 3D del distrito es 0,40×.

Las reducciones de estructura medidas entre esas capturas son aprox. 77% menos nodos, 80% menos draw calls y 74% menos memoria de vídeo. La primera captura se tomó durante una medición inicial más corta; los FPS de ambas capturas no deben compararse como un benchmark controlado.

## Límites y compromisos

- La escala 3D 0,40× suaviza/borra la imagen 3D; UI y texto mantienen resolución nativa.
- El perfil Performance usa tres paletas de materiales, por lo que simplifica diferencias de roughness/emisión. High/Balanced conservan materiales separados.
- El distrito mantiene colisiones para el recorrido: 1.211 `CollisionShape3D`, 559 cuerpos estáticos y 163 objetivos metálicos en el probe actual. No se eliminaron colisiones necesarias para traversal.
- Las cifras de FPS/tiempos de CPU de `llvmpipe` no predicen FPS en Intel/AMD/NVIDIA del usuario.
- Las ejecuciones headless todavía muestran advertencias de recursos/RID gráficos al cerrar, aunque las pruebas y el smoke test llegan a sus marcadores de éxito.

## Verificación manual requerida

1. Ejecutar el proyecto en ventana independiente (no medir dentro del viewport del editor).
2. Comprobar W/S/A/D en el punto de aparición y tras girar cámara/personaje.
3. Anotar F3 en reposo, corriendo, con Sight, en una maniobra Steel/Iron y con Focus.
4. Comprobar que la reducción de render 3D no impide distinguir monedas, anclajes ni líneas azules.
5. Si el equipo aún permanece por debajo de 20 FPS, registrar GPU, CPU, resolución de escritorio y los valores F3. No seguir bajando calidad sin saber si el cuello es GPU, CPU o driver.
