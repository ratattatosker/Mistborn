# MISTBORN — ALLOMANCY SHARED POWER REDUCTION 01

## Motivo

El playtest real mostró que Steel/Iron y el salto alomántico mantenían demasiada potencia vertical y demasiado tiempo de vuelo.
La corrección se hace en la autoridad compartida, no con tres valores independientes.

## Regla vigente

Steel, Iron y Coin Jump deben derivar su potencia del mismo `MistbornAllomanticForceModel`.

Valores compartidos vigentes:

- `BASE_FORCE_NEWTONS = 2400 N`
- `PLAYER_MASS = 75 kg`
- `HERO_STRENGTH = 1.20`
- `HERO_BURST_DURATION = 0.25 s`
- `MAX_TRAVERSAL_SPEED = 50 m/s`
- Coin Jump: reutiliza la misma interacción de Steel sobre la moneda tras contacto con suelo; no tiene velocidad inicial propia

## Intención de feel

La potencia sigue siendo claramente superior al movimiento normal, pero deja de lanzar al personaje varios edificios hacia arriba y reduce el tiempo suspendido en el aire.

La reducción se aplica a los tres sistemas a la vez. No existe una potencia especial para Coin Jump ni una segunda escala exclusiva para Steel o Iron.

## Steel / Iron

La fuerza continua usa `force_magnitude(distance, strength)` con la misma autoridad compartida. Sus controladores usan `MistbornAllomanticForceModel.HERO_STRENGTH` como multiplicador heroico común.

## Coin Jump

Coin Jump no obtiene una velocidad vertical independiente. Después de que la moneda toca una superficie de suelo válida, reutiliza exactamente `MistbornTargetable.apply_allomantic_interaction(&"steel", ...)` sobre esa misma moneda, usando `HERO_STRENGTH` y la misma autoridad de fuerza que Steel/Iron. La respuesta se limita a `HERO_BURST_DURATION` para conservar una maniobra corta y controlable.

El contrato de gameplay se conserva:

- `Space + Space`
- sólo desde el suelo
- conserva velocidad horizontal
- control aéreo normal
- la moneda se lanza hacia abajo como causa visual
- la moneda aérea no puede propulsar
- Steel/Iron/Coin Jump no secuestran el yaw de cámara


## Sincronización obligatoria

No existen multiplicadores de potencia locales para Steel o Iron. Ambos usan directamente `HERO_STRENGTH` del modelo común. Coin Jump reutiliza la interacción de Steel sobre la moneda tras contacto con suelo y no tiene una velocidad propia.


## Superseded by Shared Power Reduction 02 — 2026-10-05

This document is historical. The current shared authority is:

- `BASE_FORCE_NEWTONS = 1450 N`
- `MAX_TRAVERSAL_SPEED = 34 m/s`
- `HERO_STRENGTH = 1.20`
- `HERO_BURST_DURATION = 0.25 s`

Steel, Iron and Coin Jump must all use this same power authority. The reduction is intended to lower excessive vertical displacement and total airborne time while keeping Allomancy clearly stronger than normal locomotion. Normal gravity remains `9.81 m/s²`; no separate gravity model is introduced for Steel/Iron/Coin Jump.
