# Acero y Hierro (S-AC / S-HI)

Pilares: P01, P02, P03, P04, P07, P11. Referencias: R01–R10, R13.

## S-AC-01 — Física canónica, sin volante de cámara
- Fuerza en la línea centro-del-alomántico ↔ metal. Acero aleja, Hierro acerca.
- Se mueve el más ligero/menos anclado. Si el metal está anclado (farola, reja, clavo
  en la piedra), te mueves tú; si es una moneda suelta, se mueve la moneda; si hay
  empate, ambos.
- La fuerza decae **gradualmente** con la distancia (R13: el corte brusco al límite se
  percibe como fallo).
- La cámara **solo selecciona**. Subir = empujar algo debajo; nunca mirar al cielo.

## S-AC-02 — Selección de objetivo visible (P04)
- Puntuación: alineación con la cámara (40 %), alineación con la intención de
  movimiento WASD (30 %), distancia (20 %), utilidad (masa/anclaje) (10 %).
- El objetivo elegido se marca **antes** de pulsar, con los estados de R10:
  gris = fuera de alcance, azul = usable, azul con flecha hacia ti = te moverás tú,
  flecha hacia el metal = se moverá él, tachado = bloqueado.
- Ciclo rápido entre los 2–3 mejores con la rueda del ratón.
- Mantener el botón **fija** el objetivo hasta soltar (AoT R06): sin cambios inesperados.

## S-AC-03 — Previsualización de resultado
Línea azul fina al objetivo + flecha de quién se mueve + arco de trayectoria
estimada (solo mientras se mantiene el foco/apuntado). Resuelve V03.

## S-AC-04 — Ancla bajo los pies («subir»)
- Acción dedicada **Empujar abajo** (Espacio mantenido en el aire; no hace falta mirar al
  suelo): el sistema elige el metal **por debajo** del jugador más
  útil; si no hay, suelta una moneda y la empuja (canon: el saltamonedas).
- Mantener = subir; soltar = caer. Con dirección WASD el empuje se inclina hasta 25°
  (empujas una moneda que cae algo por detrás de ti).
- Una moneda por pulsación. Nunca monedas al pulsar dos veces el salto (V05).

## S-AC-05 — Monedas
- Bolsa de monedas visible (número). Recoger monedas del suelo con Hierro al pasar.
- Tirar un puñado = disparo (combate, P11). Soltar una = ancla (traversal).
- Una moneda gastada en ancla queda en el mundo y se puede reutilizar con Hierro.

## S-AC-06 — Verbos aéreos (P02)
| Verbo | Entrada propuesta | Efecto | Ref |
|---|---|---|---|
| Cambiar ancla | Q/E sobre otro metal | Encadena sin perder impulso | R01, R08 |
| Empujar abajo | Espacio mantenido | Sube / frena la caída | canon |
| Picado de Hierro | E sobre metal bajo y delante | Convierte altura en velocidad horizontal | R03 |
| Empujón lateral | Q + dirección, metal cercano | Dash corto de corrección | R07 |
| Freno de capa | sin metal: abrir capa (Ctrl) | Reduce la velocidad terminal; sin planear | (P12: no es un ala) |
| Golpe en picado | ataque en el aire sobre enemigo | Peltre + caída = derribo | R03, R11 |
Regla de diseño: en cualquier tramo aéreo > 1,5 s debe haber al menos un verbo
con objetivo válido; si el nivel no lo ofrece, el nivel está mal (P06).

## S-HI-01 — Hierro como tirón con impulso (R05)
- Conserva el impulso de entrada; llegar a una cornisa = **aterrizaje suave**
  automático (evita el rebote contra la pared criticado en Far Reach).
- Tirar de objetos ligeros los atrae a la mano (desarmar, recoger monedas, viales).
- Tirar de un ancla mientras caes = péndulo (sin cuerda: el tirón cambia la dirección).

## S-AC-07 — Combate con Acero/Hierro (P11)
Empujar la armadura/espada del guardia (derribo o desarme), monedas como disparo,
tirar de un escudo para abrir guardia. El metal que atraviesa un cuerpo no responde.

## S-AC-08 — Tacto
Pausa de impacto de 2–4 fotogramas al anclar; temblor ligero proporcional a la fuerza;
sonido metálico con tono según la masa del ancla; la capa se tensa hacia atrás.

## Estado de implementación (2026-12-08, Pass 23, ejecutado en Godot 4.7.2: B1–B12 12/12; sin probar con una persona)
| Código | Estado |
|---|---|
| S-AC-01 | Hecho: el intent no depende de la inclinación de la cámara (elevación fija + ±15°). |
| S-AC-02 | Hecho: rueda entre los 3 mejores, estados LEJOS/TAPADO, objetivo fijo al mantener. |
| S-AC-03 | Hecho: línea fina, TÚ/METAL, arco de trayectoria con Foco. |
| S-AC-04 | Hecho: Empujar abajo con Espacio mantenido sobre un metal anclado debajo (inclinación WASD ≤ 25°). **Decisión del director (2026-12-08): una moneda solo sale con Espacio×2.** Salto + segunda pulsación = salto con moneda; cayendo = frena mientras mantienes; justo antes de un aterrizaje que dolería = aterrizaje con moneda (S-PE-03). |
| S-AC-05 | Parcial: bolsa visible; monedas aún infinitas (decisión pendiente). |
| S-AC-06 | Freno de capa **retirado** (director, 2026-12-08: la capa de bruma es solo visual). Agacharse va en C. Empujón lateral y picado de Hierro ya los cubren la intención y la física. |
| S-AC-07 | Hecho en parte (2026-12-08): empujar la armadura derriba al guardia y tirar de ella lo arrastra; contra una pared te mueves tú. Pendiente: desarmar (tirar solo de la porra) y abrir la guardia de un escudo. Prueba: `tests/guard_metal_playtest`. |
| S-AC-08 | Hecho: pausa de impacto, temblor, clang por masa, zumbido mientras actúa y capa procedural que se tensa al anclar. |
| S-HI-01 | Cubierto por la llegada de Pass 22 y la física; sin código nuevo. |
Detalle: `docs/PASS_23_BIBLIA_ACERO_HIERRO.md`. Interruptor: `Player.bible_controls`.
