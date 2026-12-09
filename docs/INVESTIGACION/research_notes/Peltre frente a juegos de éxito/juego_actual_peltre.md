# Peltre: cómo funciona hoy (mediciones, 2026-12-09)

**Método.** Sonda propia en el motor real (Godot 4.7.2 sin pantalla, física a 60 Hz) sobre la rama de trabajo en el commit 0705b98. La sonda vive en el scratchpad, no en el repo. Los valores sin medir salen del código, con el archivo indicado.

Código: `scripts/metals/pewter_controller.gd`, `scripts/player/player_controller.gd`, `scripts/metals/player_vitals.gd`, `scripts/metals/flask_controller.gd` y `scripts/ai/guard.gd`.

## Cuerpo (medido)

| | Sin Peltre | Con Peltre |
|---|---|---|
| Andar | 4,60 m/s | 5,98 m/s (×1,30) |
| Correr | 7,40 m/s | 11,10 m/s (×1,50) |
| Altura de salto | 1,80 m | 3,73 m (×1,45 en velocidad) |
| Agachado | 2,5 m/s | 2,5 m/s (sin cambio) |

- **Ruido de pasos** (`player_controller.gd`, sonoridad en metros):
  - Agachado, 2,5. Andando, 8.
  - Corriendo por debajo de 11 m/s, 18; por encima, 24.
  - Correr con Peltre (11,1 m/s) pasa de 18 a **24 m**. Hoy el Peltre hace más ruido al correr; agachado no cambia nada.
- **Otros efectos** (código):
  - Daño recibido ×0,70; fuerza ×2,2.
  - Caída segura hasta 40 m/s (sin Peltre, 19 m/s).
  - Cornisas alcanzables a 2,6 m (sin Peltre, 1,6 m).
  - Ventana de reflejos ×1,4; suelo firme hasta 62°.
- **Gasto:** 1 u/s quemando (reserva de 100, unos 100 s).

## Curación (medida)

- Con Peltre, la vida sube de 40 a 100 en **5,0 s** (incluido 1 s de espera tras el daño). Gasta **26 u**, de las que unas 21 son curación (0,35 u por punto de vida) y el resto es el gasto de quemarlo.
- Sin Peltre: regeneración de 1,5 vida/s tras 6 s sin daño (`player_vitals.gd`).

## Arrastre (medido): existe, aunque el director no lo quiere

- Correr 20 s con Peltre acumula una tensión de 6,0 (0,3 por segundo corriendo). Al apagarlo, como supera el umbral de 4, empieza el arrastre: 8,4 s con severidad 0,08.
- Durante el arrastre, **correr baja a 3,56 m/s**: menos que andar sin Peltre.
- Si el Peltre se agota con una tensión ≥ 25, el cuerpo «se derrumba» y recibe 35 de daño (`body_crash`).
- Avivar (que da más tensión) lo rechaza la reserva, así que hoy el arrastre solo llega por correr.

## Combate y sigilo (código)

- **No existen:** ataque cuerpo a cuerpo del jugador, derribo silencioso, agarre, cargar o esconder cuerpos.
- **Golpe del guardia:** 22 de daño, alcance 1,7 m, preparación 0,55 s, recarga 1,2 s (`guard.gd`). Contra 100 de vida, el jugador cae en 5 golpes sin Peltre y en 7 con él (15,4 por golpe).
- Golpear al jugador emite un ruido de impacto de 12 m.
- No hay cadáveres: los guardias quedan aturdidos o derribados, nunca muertos (ver `01_ACERO.md`).

## Frasco (código)

- **Uno solo**, con 3 cargas (mejorable a 6). Da +45 a **todos** los metales.
- Al beber:
  - La animación dura 1,1 s y el efecto llega a los 0,6 s.
  - Durante la animación, el movimiento baja a ×0,35, sin correr ni saltar; el Acero y el Hierro siguen disponibles.
- **Recarga:** las cargas se recuperan en los refugios y al morir. Un frasco suelto en la ciudad da una carga.
- El director decidió que cada metal tenga su propio frasco y que el de Peltre funcione como el Estus.

## Entradas

- R enciende y apaga el Peltre (`burn_pewter`); G bebe; C se agacha. Con la decisión de la rueda (2026-12-09), R desaparece como interruptor.

## Resumen de brechas medidas

1. **Arrastre.** Existe (correr 20 s → 8,4 s sin poder correr) contra la decisión «sin arrastre».
2. **Faltan los verbos que pide el director:** derribo silencioso, cargar y esconder cuerpos, combate cuerpo a cuerpo.
3. **Ruido.** El Peltre empeora el sigilo al correr (pasos de 24 m) y no aporta nada agachado.
4. **Frasco único** de todos los metales, contra «cada metal su frasco».
5. **Sin cadáveres:** esconder cuerpos no tiene sentido hasta que existan cuerpos que encontrar.
