> **HISTÓRICO / SUPERSEDED:** Los números de este documento pertenecen al pass anterior. La autoridad vigente está en `docs/historico/ALLOMANCY_SHARED_POWER_REDUCTION_01.md`.

# MISTBORN — COIN JUMP SHARED POWER AUTHORITY 01

## Regla vigente

Coin Jump debe tener la misma autoridad de potencia que Steel/Iron. No utiliza una escala de potencia separada.

El lanzamiento vertical se calcula como un **burst corto** derivado de la misma autoridad de fuerza alomántica:

- `HERO_STRENGTH = 1.20`
- `HERO_BURST_DURATION = 0.25 s`
- `hero_burst_speed() = player_acceleration(0 m, HERO_STRENGTH) * HERO_BURST_DURATION`

Con los parámetros actuales eso produce **16 m/s** de velocidad vertical inicial.

## Por qué

Steel e Iron aplican la fuerza compartida continuamente mientras el jugador mantiene la acción. Coin Jump, por diseño, es un salto único que además lanza una moneda; por tanto se conserva la misma autoridad de potencia, pero se comprime temporalmente para obtener una respuesta fuerte e inmediata sin volver a introducir una segunda capa de física continua.

## Contrato de jugador

- Space + Space.
- Sólo desde el suelo.
- Conserva la velocidad horizontal existente.
- Mantiene control aéreo.
- No fuerza la cámara.
- La moneda lanzada no aplica fuerza al jugador.
- La moneda sigue obedeciendo el alcance compartido de 45 m y la regla de contacto con el piso.
