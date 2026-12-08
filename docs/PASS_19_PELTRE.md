# Pass 19 — Peltre, reservas de metal, vida y cornisas

## Controles
- **R** quema / apaga el Peltre. **Shift con Peltre ardiendo = avivarlo** (al moverte).
- Abajo a la derecha: barra de Peltre (gris = ardiendo, dorada = avivado, rojiza = agotamiento) y vida (solo aparece si te has hecho daño).
- Frascos de metal (brillo azul): en la plaza, en balcones de las fortalezas y en algunas azoteas. Tócalos para beber: +40 de cada metal. Reaparecen al minuto.
- Opciones (Esc) → JUEGO → "Daño por caída" para desactivarlo.

## Qué hace (medido en Godot 4.7.2)

> **Superado en Pass 22:** gravedad 15 m/s², salto de 2,0 m, caída segura 19/40/60 m/s, 4 de daño por m/s, cornisas a 2,4/4,0 m y Peltre instintivo al aterrizar. Ver `docs/PASS_22_FEEDBACK_BETA.md`.
| | Sin Peltre | Ardiendo | Avivado |
|---|---|---|---|
| Salto | 1,26 m | 2,61 m | 3,76 m |
| Andar | 4,6 m/s | 6,0 m/s | — |
| Correr | 7,4 m/s | 11,1 m/s | 14,1 m/s |
| Caída sin daño | hasta 13 m/s (~8,6 m) | 27 m/s (~37 m) | 45 m/s (casi todo) |
| Cornisa alcanzable (sobre los pies) | 1,6 m | 2,6 m | 2,6 m |
| Consumo | — | 1 /s (100 s) | 6 /s (~17 s) |

- **Agotamiento del Peltre (canon):** avivar acumula tensión (1 por segundo). Si dejas de quemar con ≥ 4 de tensión, el cuerpo cae: 1,5 s por punto (máx. 15 s), andas al 55 %, saltas al 65 % y no puedes correr. Volver a quemar lo aplaza.
- **Daño por caída:** 9 de vida por cada m/s por encima del límite. Vida 100, se regenera a los 4 s. A 0 te derrumbas y te levantas en el último sitio tranquilo donde estuviste de pie.
- **Cornisas:** en el aire, empujando contra una pared, si el borde está a tu alcance y hay sitio arriba, te subes (0,24 s). Nunca mientras mantienes Q/E.
- Hierro y Acero siguen sin gastar metal (marcados "infinitos"); el sistema de reservas ya los soporta.

## Archivos
`scripts/metals/`: `metal_reserves.gd` (los 8 metales usarán esto), `pewter_controller.gd`, `player_vitals.gd`, `ledge_mantle.gd`, `metal_hud.gd`, `metal_vial.gd`.
Todos los números son `@export`: se ajustan en el inspector (Player → Pewter / Vitals / Mantle).

## Pruebas
`tests/pass19_pewter_playtest.tscn`: 19/19. El resto sigue igual: 51/51, 22/22, 12/12, 14/14.

## Cuando puedas jugar (5 minutos)
1. En la plaza: salta sin Peltre, con R, y con R + Shift corriendo.
2. Corre avivado por el bulevar 10 s y apaga (R): nota el agotamiento.
3. Súbete a una casa skaa saltando contra la fachada (con Peltre llegas al primer piso).
4. Vuela con Acero, suelta y cae: sin Peltre te duele, con Peltre no.
