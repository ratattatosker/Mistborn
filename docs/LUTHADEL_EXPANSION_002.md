# Luthadel Expansion 002 — entorno urbano inicial

**Build:** `Mistborn_002_Luthadel_City_Expansion_002`  
**Engine:** Godot 4.7.2  
**Fecha:** 2026-12-04

## Objetivo

Ampliar la calle principal existente sin convertir la ciudad en un greybox de cubos grises. La geometría mantiene una silueta monumental y densa, con materiales de ladrillo, piedra húmeda, hierro oxidado, madera, cubiertas oscuras, lonas color vino y cristales cálidos. Es una primera pasada procedural de arquitectura modular, no el acabado artístico final.

## Distritos y elementos creados

`LuthadelCity.build()` invoca `LuthadelCityExpansion.build()` y añade `Luthadel_Expansion_002`:

- **Channerel:** cauce longitudinal, márgenes de piedra, paseos laterales y dos puentes metálicos transitables.
- **Barrio skaa occidental:** doce viviendas compactas de ladrillo, cubiertas inclinadas, huecos profundos, cristales, puertas y detalles de hierro; callejón con paso elevado.
- **Distrito industrial oriental:** ocho naves/talleres de ladrillo, ventanas altas, chimeneas de distintas alturas y collarines metálicos.
- **Mercado de ribera:** plaza pavimentada, seis puestos con lonas color vino y una fuente baja.
- **Recinto de Kredik Shaw:** volumen central escalonado, seis torres de alturas desiguales con puntas cónicas, ventanas verticales profundas, portal escalonado, contrafuertes y patio de aproximación. La silueta es una interpretación de trabajo, no una reproducción canónica medida.
- **Muralla sur:** tramo visible con puerta y reja, más un paso de agua bajo un dintel para que el Channerel continúe al otro lado. No representa todavía el perímetro completo ni las ocho puertas canónicas.

## Geometría y rendimiento

- La arquitectura nueva se agrupa en **50 lotes MultiMesh** por distrito y material.
- Se generan **65 CollisionShape3D** simplificadas para suelo, edificios, mercado, puentes, ribera, recinto y muralla.
- Se incorporan **7 anclajes alománticos**: tres en puentes, uno en una chimenea, uno en Kredik Shaw, uno en la puerta sur y uno en el paso de agua.
- Los anclajes conservan los grupos y propiedades metálicas usados por Steel/Iron; no se añade un nuevo sistema de targeting.
- Se ha calentado ligeramente la iluminación ambiental y el fondo para que la arquitectura conserve el carácter nocturno/ceniciento sin desaparecer en negro. Los cristales cálidos son selectivos.
- El medidor de rendimiento está integrado en `main.gd`. F3 oculta/muestra el panel; muestra FPS, milisegundos aproximados por frame (1000/FPS), tiempo de proceso CPU, física, draw calls y objetos renderizados.

## Inicio y escenas

- `project.godot` inicia ahora `scenes/main.tscn`, que instancia la ciudad.
- `scenes/playground.tscn` permanece disponible como laboratorio aislado de traversal.
- Resolución base del proyecto: 1280×720. Renderer: Compatibility.

## Validación efectuada

- Godot **4.7.2** abrió el proyecto en modo editor y completó el escaneo de scripts sin errores de parseo.
- Smoke test de escena principal: `LUTHADEL_MAIN_RUNTIME_OK | batches=50 | colliders=65 | anchors=7 | fps_hud=present`.
- Pruebas estáticas Python: 11/11 correctas.
- La captura gráfica se hizo con Mesa **llvmpipe** (renderizado por software), no con la Intel HD 620 del equipo objetivo. Sus FPS y tiempos no deben usarse como referencia de rendimiento real.
- La salida de estos pequeños harnesses de Godot muestra avisos de liberación de recursos al cerrar el proceso; la escena se construye y los asserts del smoke test pasan, pero no se certifica el teardown del renderer.

## Pendiente antes de considerar la ciudad lista

1. Ejecutar el proyecto en el portátil Intel HD 620 y medir FPS, frame time y draw calls con F3, a 1280×720.
2. Recorrer ambos puentes, los paseos del canal, las colisiones de tenements y el acceso al recinto en tercera persona.
3. Ajustar escala y rutas tras observar al jugador moviéndose; el smoke test comprueba existencia y carga, no navegabilidad real.
4. Modelar fachadas por módulos con más variación de silueta, cornisas, balcones, puertas y detalles; revisar materiales/texturas estilizadas.
5. Completar la geografía de muralla y puertas cuando se concrete el perímetro urbano, en lugar de inventar una forma rectangular final.
6. Reapuntar y ejecutar `tests/player_core_playtest.gd` con el mapa actual.
