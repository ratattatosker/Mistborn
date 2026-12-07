# Mistborn — HUD code-only pass

La interfaz actual se construye únicamente mediante GDScript y nodos `Control` generados en runtime; no depende de assets gráficos externos.

## Salud

La barra superior izquierda usa una carcasa metálica compacta, relleno, rastro de daño, marcas segmentadas y un flash breve al recibir daño. No muestra texto explicativo ni números.

## Controles

Los controles son contextuales y aparecen solo cuando una acción tiene sentido en el estado actual. Las teclas utilizan cápsulas dibujadas con `StyleBoxFlat`; el panel se desvanece suavemente al cambiar de contexto.

## Monedas

El contador queda siempre visible mientras existe el sistema de traversal y recibe un pequeño pulso cuando cambia la cantidad.

## Minimapa

El minimapa es circular, rota el mundo con el jugador y mantiene al jugador orientado hacia arriba. Usa únicamente primitivas seguras (`draw_line`, `draw_rect`, `draw_circle`, `draw_arc` y un triángulo válido para los marcadores). No utiliza la triangulación de polígonos recortados que causó el error `invalid polygon data / triangulation failed`.

## Alcance

Esta pasada mejora presentación y legibilidad sin introducir arte externo ni reabrir las librerías congeladas.
