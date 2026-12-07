# Allomancy Shared Power Reduction 02 — 2026-10-05

## Authority vigente

Steel, Iron y Coin Jump comparten una sola autoridad de potencia.

- `BASE_FORCE_NEWTONS = 1450 N`
- `MAX_TRAVERSAL_SPEED = 34 m/s`
- `HERO_STRENGTH = 1.20`
- `HERO_BURST_DURATION = 0.25 s`

## Intención de feel

El pass anterior (2400 N / 50 m/s) producía demasiado desplazamiento vertical y demasiado tiempo suspendido. Se reduce la autoridad común en un solo punto para que los tres sistemas bajen juntos.

La gravedad normal del Player Core permanece en `9.81 m/s²`. No se crea una potencia ni una gravedad independiente para Coin Jump. La reacción Allomántica sigue pudiendo vencer la gravedad cuando la geometría/objetivo produce una componente vertical suficiente.

## Regla de sincronización

No existen multiplicadores locales de potencia para Steel o Iron. Coin Jump reutiliza la misma interacción Steel sobre la moneda después del contacto con el suelo. Cualquier modificación futura de potencia debe cambiar este modelo y, por definición, afectar a los tres sistemas.

## Estado

Corrección de feel/regresión; no consume prompt de producción.
