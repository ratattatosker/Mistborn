# Traversal Feel Pass 10 — Intención direccional y Focus de maniobra

## Objetivo

Steel e Iron deben ayudar al jugador a continuar un movimiento deseado utilizando únicamente reacciones físicas reales de objetivos metálicos. El selector no debe inventar un vector de fuerza ni retargetear durante una pulsación.

## Selección de objetivo en 3D

En la primera pulsación válida de Q/E, el selector calcula la intención a partir de la cámara y de la entrada:

- W: hacia delante relativo a la cámara.
- S: hacia atrás.
- A/D: lateral relativo a la cámara.
- Space: componente ascendente.
- W + Space: diagonal hacia delante y arriba.
- Otras combinaciones: suma vectorial normalizada de las direcciones solicitadas.

Cada candidato se evalúa utilizando `get_allomantic_player_reaction_direction()` del objetivo:

- Iron: reacción del jugador hacia el metal.
- Steel: reacción del jugador en sentido opuesto al metal.

La alineación 3D de la reacción real con la intención es la señal primaria. Distancia, legibilidad en pantalla y prioridad solo desempatan candidatos físicamente similares. La adquisición se rechaza si ningún candidato supera `minimum_intent_alignment`; no hay fallback a una fuerza que contradiga la entrada.

El objetivo adquirido permanece fijo hasta soltar Q/E. Cambiar WASD o Space después de comenzar la pulsación no retargetea la acción. La siguiente pulsación es una nueva adquisición.

## Red de anclajes del spawn

El inicio de Luthadel ahora contiene:

- Once placas metálicas físicas de soporte, cada una con StaticBody3D, colisión y Targetable.
- Un andamio elevado sobre la zona de inicio, con plataformas y pasarelas metálicas/estructurales targetables.

Esto permite probar reacciones reales:

- Steel puede empujar alejándose de placas situadas bajo el jugador, produciendo una reacción ascendente.
- Iron puede atraer hacia los anclajes elevados, produciendo una reacción ascendente.
- Placas exteriores y plataformas laterales ofrecen combinaciones diagonales.

Los anclajes no aplican impulsos por sí mismos. La única fuente de aceleración sigue siendo el resolver alomántico compartido.

## Asistencia de caída de Steel/Iron

Mientras Steel o Iron está activo, o durante la pequeña ventana de encadenamiento de su liberación, la gravedad descendente utiliza `allomantic_fall_gravity_scale = 0.24` y la caída se limita a `allomantic_max_fall_speed = 7.5 m/s`.

Esto solo actúa cuando `velocity.y < 0`. No mantiene el ápice, no añade elevación y no modifica la velocidad al soltar. La continuidad vertical sigue dependiendo de anclajes y de la fuerza alomántica real.

## Allomantic Focus — comportamiento ampliado

Input: mantener Ctrl.

- Mundo dinámico registrado: 0.20× por defecto, transición 0.08 s.
- Personaje, cámara, controles e interfaz: tiempo 1.0×.
- Engine.time_scale permanece 1.0.
- Mientras está en el aire y desciende, Focus reduce la aceleración gravitatoria a 0.55× y limita la caída a 8.5 m/s. Esta es una asistencia de maniobra explícita, separada de la dilatación temporal.
- Durante traversal alomántico, el control de dirección aérea utiliza 1.65× la tasa normal mientras Focus está sostenido.
- Focus no crea impulso ascendente, no reemplaza la fuerza de Steel/Iron y no cambia el objetivo adquirido.
- HUD: panel superior con `ALLOMANTIC FOCUS [CTRL HELD] · WORLD 0.20×` y bordes cian.

Actualmente las monedas son los principales objetos dinámicos registrados en el distrito. Futuros enemigos, proyectiles y objetos físicos deben integrarse con el contrato de tiempo selectivo, incluyendo sus IA, animaciones y temporizadores.

## Renderizado y calidad

- Renderer configurado: Forward+.
- Si el dispositivo inicializa Forward+, se utiliza FSR1 a escala 0.82 por defecto, sharpness 0.0, UI a resolución nativa y MSAA desactivado.
- F7 recorre 0.70 / 0.78 / 0.86 / 0.94.
- Si el driver obliga a caer a Compatibility/OpenGL, la escena se renderiza a escala 3D 1.0 para no introducir blur por upscaling bilineal.
- MSAA, SSAO, SSIL, SDFGI, glow, volumetric fog y sombras dinámicas están desactivados para reducir coste en la GPU integrada.

## Límites conocidos

- Forward+ no pudo ser ejecutado en el banco Xvfb de validación porque no expone `VK_KHR_surface`; Godot cayó a Compatibility. El proyecto sí queda configurado para Forward+ y la rama de fallback quedó probada. La confirmación del renderer activo y del rendimiento debe hacerse en el PC Intel HD 620 del usuario.
- Los tests automatizados verifican dirección física y selección de candidatos, pero no sustituyen una prueba subjetiva del jugador.
- El mapa de prueba todavía no contiene enemigos/NPC móviles, por lo que Focus sobre IA y combate queda pendiente.
