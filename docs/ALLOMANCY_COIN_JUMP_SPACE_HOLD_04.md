# Allomancy — Coin Jump Space Hold 04

## Input

- Primer `Space`: salto normal.
- Segundo `Space` durante la ventana de seguimiento: inicia Coin Jump.
- `Space` mantenido: mantiene la reacción alomántica una vez que la moneda ha tocado suelo válido.
- `Space` soltado: detiene la reacción inmediatamente.
- `Shift` no participa.

## Causalidad visible

La moneda se lanza hacia el piso y es la explicación visual del movimiento. Mientras está en el aire nunca impulsa al jugador. Cuando toca una superficie de suelo válida, Coin Jump reutiliza exactamente la interacción de Steel sobre esa moneda.

## Duración y control

No existe un temporizador de burst para Coin Jump. El jugador controla la duración manteniendo o soltando `Space`. El aterrizaje no cancela el estado automáticamente. La velocidad total sigue limitada por `MistbornAllomanticForceModel.MAX_TRAVERSAL_SPEED`.

## Potencia

Coin Jump no tiene potencia ni velocidad propia. Usa la misma autoridad compartida que Steel/Iron (`BASE_FORCE_NEWTONS = 1450`, `HERO_STRENGTH = 1.20`, `MAX_TRAVERSAL_SPEED = 34 m/s`).

## Cámara

Coin Jump no auto-orienta el yaw de la cámara hacia el objetivo. El jugador conserva la cámara y el control aéreo.

## QA

La regresión principal es que Coin Jump debe seguir activo durante más de cualquier duración histórica de burst mientras `Space` se mantenga pulsado y debe terminar inmediatamente al soltarlo. Una moneda aérea no debe producir reacción.
