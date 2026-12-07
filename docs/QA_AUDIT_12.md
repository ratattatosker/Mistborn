# MISTBORN — QA AUDIT 12 / REVISIÓN POST-ERROR

Fecha: 2026-10-06
Motor objetivo: Godot 4.7.2 stable
Base: `Mistborn_TargetingFix_12_FULL_QA_AUDITED`

## Error real detectado por Godot

El proyecto tenía un error de parseo en `scripts/traversal_controller.gd`: había un `if _player != null and not _player.is_on_floor():` en la línea 133 sin cuerpo indentado. Ese error impedía que Godot registrara `MistbornTraversalController` como clase global válida.

Por eso aparecían también errores secundarios en `camera_rig.gd`, `player_controller.gd` y `main.gd` del tipo `Could not parse global class "MistbornTraversalController"` y fallos de inferencia de variables. Esos mensajes eran consecuencias del error raíz, no cuatro problemas independientes.

## Correcciones aplicadas

1. Se eliminó el `if` vacío que bloqueaba el parseo de `traversal_controller.gd`. Se conserva el comportamiento de Coin Jump: la moneda debe establecer contacto con el suelo antes de producir la reacción alomántica.
2. Se hicieron explícitas las declaraciones de `traversal`, `coin_jump_active` y `allomantic_traversal` en `player_controller.gd` y `traversal` en `main.gd`, evitando que un fallo de resolución de la clase vuelva a producir mensajes ambiguos de inferencia.
3. Se limpiaron uniforms de shader declarados pero no utilizados y las escrituras de parámetros correspondientes, para reducir warnings reales de shader (`unused_uniform`). No se ha añadido ninguna mecánica nueva con esta limpieza.
4. Se retiró metadata de capas de highlight que ya no se correspondía con uniforms activos.

## Barrido estático realizado

- Todos los `.gd` revisados por balance de `()`, `[]`, `{}` y bloques con indentación incompleta.
- `class_name` globales comprobados sin duplicados.
- Referencias de recursos en escenas comprobadas contra el árbol `res://`.
- Preloads internos comprobados.
- Acciones de Input usadas por scripts contrastadas con `input_setup.gd`, que crea los defaults en `_ready()`.
- Warnings explícitos: no quedan `push_warning()`.
- `push_error()` restante pertenece únicamente al cargador opcional del personaje externo cuando se entrega un asset inválido; la ausencia del modelo por sí sola no genera ese error porque `_resolve_asset_path()` devuelve una ruta vacía.
- Shaders revisados para uniforms sin uso.
- Scripts Python de `tools/` y `tests/` validados con `python -m compileall`.

## Estado de mecánicas protegidas

No se cambió Steel/Iron ni su targeting aprobado. Steel continúa siendo de objetivo fijo mientras Q está mantenida, sin retargeting automático, y la sensación de traversal buscada sigue siendo impulso → caída → impulso → caída (`/\/\/\/\`).

## Validación pendiente

Este entorno no contiene el ejecutable de Godot, por lo que no puedo afirmar que se haya ejecutado `godot --headless --check-only` aquí. La auditoría estática no sustituye esa comprobación final en el PC del proyecto. Godot 4.7.2 es la versión estable publicada el 18 de agosto de 2026.
