# HISTORICAL / SUPERSEDED

# ALLOMANCY — STEEL / IRON SUSTAINED FIXED-TARGET 01 (SUPERSEDES DISCRETE CONTRACT)

## Nota histórica

Este documento conserva el origen del pass `DISCRETE_IMPULSE_01`, pero su contrato de input fue supersedido por `SUSTAINED_FIXED_TARGET_01`.

## Regla vigente

- `Q` (Steel) y `E` (Iron) son acciones mantenibles.
- La primera pulsación fija el objetivo.
- Mientras la tecla permanezca pulsada, se sigue aplicando la misma interacción al mismo objetivo.
- Soltar termina la acción.
- Sólo una nueva pulsación después de soltar puede adquirir otro objetivo.
- El target activo se congela durante la pulsación y no se retargetea silenciosamente.
- Se conserva la misma autoridad de fuerza y respuesta por masa.
- No se cambia la cámara ni la gravedad en este pass.

## Motivo

El comportamiento continuo convertía el traversal en propulsión tipo jetpack. La intención es producir una gramática de **fuerza sostenida sobre un anclaje fijado → soltar → reacquirir → siguiente fuerza**, manteniendo el control del jugador sobre cuándo cambia de anclaje.

## QA

`ALLOMANCY_STEEL_POWER` y `ALLOMANCY_IRON_POWER` verifican que mantener Q/E aumenta las interacciones sobre el mismo objetivo y que soltar termina la acción.


## Estado después del Distance Feel Pass 01

La regla de un impulso por pulsación se mantiene. La magnitud del impulso compartido se calibra para que una interacción típica ocupe aproximadamente 12–18 m de traversal en condiciones favorables; 24 m es un empuje fuerte y ~30 m una maniobra excepcional. El targeting puede ver hasta 45 m, pero ese alcance no promete un solo impulso de 45 m.
