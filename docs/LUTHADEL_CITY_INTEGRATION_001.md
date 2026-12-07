# Ciudad de Luthadel integrada en 001

## Qué se retiró
- El barrio procedural de `scripts/main.gd` (`_build_neighborhood`, sus objetivos, letreros, puente, muros, farolas y bloques).
- El dibujo a mano de manzanas en `scripts/minimap.gd`. Ahora el minimapa dibuja la huella real de cada parcela desde el plano.
- Las funciones auxiliares que solo usaba ese barrio. El playground de laboratorio (`playground_mode`) no cambia.
- Ceniza: partículas (`_build_ashfall`, sus variables y el bucle de caída en `_process`) y la luz `AshHaze`.
- Niebla: el `fog` del entorno en `_build_environment_lighting`. El fondo queda en color plano oscuro.

## Qué se integró desde PR177
- `scripts/luthadel_street_layout.gd`: plano fijo de parcelas, ahora ampliado.
- `scripts/luthadel_architecture_library.gd`: materiales, módulos de fachada, farolas y objetivos.
- `scripts/luthadel_building_generator.gd`: generador determinista de edificios por semilla.
- `scripts/luthadel_city.gd`: nuevo constructor de la calle. Sustituye a `luthadel_street_preview.gd` de PR177, sin jugador ni HUD propios.
- `tools/bake_luthadel_buildings.gd` y `scenes/generated_buildings/`: horneado opcional. Si existe una escena horneada para una parcela, se usa en lugar del generador.

## Adaptaciones a la API de 001
- `LuthadelArchitectureLibrary.add_target` crea un `MistbornTargetable` con las propiedades de 001. La arquitectura fija va como `ANCHOR`, con masa efectiva infinita.
- Los tipos `STRUCTURAL_METAL` y `STRUCTURAL_LIGHT` de PR177 pasan a `ANCHOR`, porque `targeting_controller.gd` solo reconoce `ANCHOR`, `COIN` y `METAL_OBJECT`.
- Los perfiles de diseño de PR177 (`ATTACHED_STREETLAMP`, etc.) se guardan como metadatos (`architecture_profile`).

## Ampliación
- Calle de 112 m a 142 m (Z de +24 a -118).
- 9 parcelas de PR177 más 12 nuevas (IDs 177301 a 177506): 21 edificios en total.
- 14 farolas de gas (antes 7) y 2 bolardos de hierro bajos como anclajes de referencia.
- 3 grupos de cajas de mercado (antes 2).

## Optimización
- `scripts/luthadel_static_batcher.gd` fusiona las piezas de caja hoja que comparten contenedor y material en una sola malla. Conserva contenedores, nombres de módulo, colisiones y objetivos.
- Al terminar la construcción se reconstruyen los resaltados de los objetivos, porque dependen de las mallas.
- Cobblestones y aceras siguen usando MultiMesh.

## Pendiente de validar en Godot 4.7.2
- Nada de esto se ha ejecutado en un motor. Hay que comprobar colisiones, escala, ritmo de las fachadas, rendimiento y resaltados de objetivos.
- `tests/player_core_playtest.gd` espera geometría del barrio antiguo (`Target_RoofAnchor_*`, `Target_Rail_W_00`, `LuthadelLamp_00`, `CityWall`). Esos casos fallarán hasta reapuntarlos a la ciudad nueva.
- `main.tscn`: el jugador empieza en (0, 0.4, 13).
