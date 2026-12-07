# Luthadel — coherencia arquitectónica 003

**Build:** `Mistborn_003_Luthadel_Architecture_Consistency_001`  
**Motor:** Godot 4.7.2 stable  
**Fecha:** 2026-12-05

## Motivo de la revisión

La primera expansión utilizaba edificios demasiado simples —volúmenes grandes con pocas ranuras y chimeneas cúbicas— que no compartían el lenguaje visual de la primera calle. Era una discontinuidad clara dentro de una misma ciudad. Esta revisión elimina ese sistema visual independiente.

## Decisión de arquitectura

Los 26 edificios añadidos se construyen ahora con `LuthadelBuildingGenerator.build_building()` y se optimizan con `LuthadelStaticBatcher.flatten_building()`, igual que los edificios de la primera calle. No existe un segundo generador de fachadas para los barrios nuevos.

El generador común aporta:

- Mampostería por hiladas con variación de tono y juntas.
- Zócalos de ladrillo donde corresponde.
- Ventanas profundas con marcos, montantes, dinteles, alféizares y arcos en las familias residenciales/cívicas.
- Puertas con umbral, jambas y paneles.
- Cornisas y bandas de sombra entre plantas.
- Pilastras y sillares de esquina.
- Balcones de hierro y sus soportes.
- Cubiertas de pizarra, mansardas, faldones a dos aguas, buhardillas y chimeneas según la familia.

## Aplicación por distrito

### Barrio skaa

Las doce viviendas usan las familias `gothic_residential` y `commercial`, con dos o tres plantas, proporciones más estrechas que las casas principales y zócalo de ladrillo. Se conserva una variación de tejados, pero no una gramática distinta.

### Distrito industrial

Las ocho fundiciones usan `family = industrial`, igual que el taller y el almacén de la primera calle. Por ello conservan la ventana industrial rectangular sin arco, ladrillo rojo, bandas de hierro, cornisas y tejado de pizarra o azotea. Las chimeneas propias se han reducido y detallado con hiladas, esquinas de piedra, collarín de hierro y remate pétreo.

### Kredik Shaw

El palacio y sus cinco torres usan `family = civic` del mismo generador, pero con un juego de materiales local de piedra ennegrecida, cubiertas oscuras y menor proporción de ventanas encendidas. La torre central se desplaza detrás del volumen principal para que sobresalga en la silueta y no quede tapada por la fachada frontal. Conserva las ventanas, pilastras, quoins, cornisas y mansardas de la familia cívica.

El diseño es una interpretación estilizada del hito de la ciudad, no un plano arquitectónico canónico a escala.

## Cambios técnicos

- `scripts/luthadel_city_expansion.gd`: sustitución de los cascarones simples de Skaa, industria y Kredik Shaw por llamadas al generador compartido.
- `scripts/luthadel_building_generator.gd`: admite `masonry_tint` y `lit_window_chance` por edificio, sin alterar la apariencia de las parcelas ya existentes que no usan esos parámetros.
- `scripts/luthadel_city_expansion.gd`: paleta oscura local para Kredik Shaw y remates industriales más articulados.
- `tools/test_luthadel_expansion_static.py`: 16 comprobaciones estáticas de integración, familias, materiales y estilo.
- `tools/test_luthadel_expansion_runtime.gd`: comprobación de 26 edificios generados dentro de la expansión.

## Comparación visual

Las capturas `mistborn_street_style_reference.png` y `mistborn_street_industrial_reference.png` muestran familias de la primera calle. `mistborn_skaa_style_revision.png`, `mistborn_industrial_style_revision.png` y `mistborn_kredik_style_revision.png` muestran las nuevas construcciones. Se tomaron con Compatibility sobre Mesa llvmpipe; sirven para revisar formas y materiales, no para medir el rendimiento de la Intel HD 620.

## Validación

- Editor Godot 4.7.2 (`--headless --editor --quit`): exit 0, sin errores de parseo ni `SCRIPT ERROR`.
- Smoke test de ciudad: `LUTHADEL_MAIN_RUNTIME_OK | batches=305 | colliders=517 | anchors=166 | generated_buildings=26 | fps_hud=present`.
- Pruebas estáticas: 16/16 correctas.
- Los tests runtime y de captura todavía producen avisos de recursos/RID del renderer al cerrar el proceso. Los asserts y las capturas se completan correctamente, pero no se declara limpio el teardown.

## Pendiente

La coherencia modular ya está unificada; eso no equivale a arte final. Siguen pendientes recorridos de jugabilidad, comprobación de escalas en tercera persona, materiales/texturas artísticas, interiores/LOD y benchmark en el portátil objetivo.
