# ALLOMANCY — STEEL / IRON HOOK FEEL PASS 01

## Objetivo

Steel e Iron deben percibirse como un tirón muy fuerte que nace desde la cintura/centro del Allomancer, no como una aceleración débil ni como un grapple automático.

## Implementación vigente

- La magnitud de fuerza sigue siendo la autoridad compartida del `MistbornAllomanticForceModel`; no se añade una potencia específica para Steel/Iron.
- La reacción se calcula desde el origen alomántico del personaje (`TargetPoint`/pelvis cuando el modelo lo proporciona), alineando la dirección física con la línea visual.
- No existe estabilización automática de la trayectoria: la velocidad previa del jugador se conserva y la nueva fuerza se suma directamente sobre ella.
- Después se aplica la misma aceleración de fuerza compartida.
- El techo común de traversal sigue siendo 34 m/s.
- No hay teleport, llegada guionizada, estabilización automática, frenado automático ni auto-yaw de cámara.

## Intención perceptual

El jugador debe sentir:

> “La fuerza alomántica me agarró desde la cintura y me lanzó/tiró con violencia hacia la relación con el metal.”

La asistencia existe para evitar que la inercia anterior haga que una fuerza legítima parezca débil. No cambia el destino ni toma el control de la cámara.

## Alcance

Este pass afecta el camino compartido de reacción usado por Steel, Iron y cualquier acción que reutilice `apply_allomantic_interaction()`, incluido Coin Jump cuando utiliza Steel sobre la moneda.

## Interacción posterior
`ALLOMANCY_MASS_RESPONSE_01` añade el reparto de reacción según masa sobre este mismo camino. La fuerza compartida no cambia; sólo cambia cuánto se expresa en el jugador y cuánto en el objetivo.
