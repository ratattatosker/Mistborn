# QA — Steel = -Iron / Forward Push Fix

Fecha: 2026-10-06

## Cambios

- `MistbornTargetable.get_allomantic_player_reaction_direction()` es la autoridad única para la dirección de reacción.
- Iron reacciona hacia el metal.
- Steel reacciona exactamente en el vector opuesto a la dirección base de Iron.
- `targeting_controller.gd` consulta esa misma función para decidir la compatibilidad direccional.
- Con input direccional, Steel usa la dirección de reacción del jugador para su cono de adquisición. Esto permite seleccionar un anclaje detrás del jugador cuando ese anclaje es el que produce una reacción hacia delante.
- La regla absoluta de descarte de reacciones hacia atrás respecto al input permanece intacta.
- Se añadió `RoofAnchor_Back` en el spawn principal, dentro de 35 m, para que Steel + W tenga un caso de prueba real.
- No se introdujo retargeting automático. Q sigue fijando un único objetivo mientras permanece mantenida.
- Se conserva la trayectoria aprobada impulso → caída → impulso → caída (`/\/\/\/\/`).

## Barrido estático

- GDScript revisados: 18
- Escenas TSCN revisadas: 4
- Bloques `if/elif/else/for/while/match/func` sin cuerpo: 0
- `class_name` duplicados: 0
- Recursos referenciados desde TSCN que no existen: 0
- Python `compileall`: PASS

## Limitación

No se ejecutó `godot --headless --check-only` porque el ejecutable de Godot no está disponible en este entorno. La validación estática no sustituye una compilación real del editor.
