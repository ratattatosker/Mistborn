# Pass 23 — Biblia: Acero y Hierro (primera implementación)

Fuente: `docs/BIBLIA/04_ACERO_HIERRO.md` (S-AC / S-HI) y el análisis del vídeo del
2026-12-07 (`docs/BIBLIA/01_ANALISIS_VIDEO_2026-12-07.md`).

> **Estado: escrito, NO ejecutado.** En este entorno no hay binario de Godot. No se ha
> abierto el editor ni se ha corrido ninguna prueba. Todo lo de abajo sale de leer el
> código. La prueba nueva `tests/bible_steel_iron_playtest.tscn` todavía no se ha
> ejecutado nunca.

## Qué cambia

| Código | Problema (vídeo) | Cambio |
|---|---|---|
| S-AC-01 / P01 / Q-A02 | V01: para subir con Q había que mirar al cielo | El intent de Acero ya no copia la inclinación de la cámara. La dirección horizontal sale de la cámara (yaw) + WASD. La elevación es fija: 25° con WASD y 50° sin WASD. A eso se suma solo un 30 % de la inclinación de la cámara, con un tope de ±15°. Agachado = trayectoria plana. `allomantic_aim_model.build_bible_intent_direction()`. |
| S-AC-04 | V02/V05: mucho tiempo en el aire sin nada que hacer; monedas al pulsar dos veces | **Empujar abajo** = Espacio mantenido en el aire. Primero busca el metal anclado más útil por debajo (cono de 35°) y te empuja de él. Si no hay ninguno, suelta **una** moneda y la empuja. Al soltar Espacio se acaba. |
| S-AC-04 | V05 | El doble toque Espacio×2 ya no existe. Un toque en el suelo = salto (con buffer y coyote). Si saltas y mantienes Espacio 0,20 s en el aire, eso es **Empujar abajo**: el salto con moneda canónico. Si pulsas en el aire a más de 2,6 m del suelo, empieza al instante (el freno). |
| S-AC-04 | — | Con una dirección WASD, el empuje de la moneda se inclina hasta 25° hacia donde vas. Contra un metal anclado se usa la línea canónica, sin inclinación. |
| S-AC-02/03 | V03: no se sabía qué iba a pasar | Debajo del marcador del objetivo aparece **TÚ** (azul, flecha hacia ti: te mueves tú) o **METAL** (ámbar, flecha hacia el metal: sale volando él), antes de pulsar. Sale del mismo resolvedor de masa/apoyo que la física (`would_player_receive_response`). |
| S-AC-03 | V13: haz blanco y grueso | La línea activa es azul saturado y más fina: brillo 3,2 → 1,5 y grosor ×2,1 → ×1,4. |
| S-AC-04 | — | Si Q está mantenido, su rearme espera mientras dura Empujar abajo. |

## Interruptor y compatibilidad
- `MistbornPlayerController.bible_controls` (true por defecto). Con `false` vuelve
  exactamente el esquema de Pass 22: Espacio×2, intent guiado por la inclinación de la
  cámara y moneda de frenado.
- Las pruebas que verifican contratos de Pass 22 fijan `bible_controls = false` al
  arrancar: `player_core`, `pass17`, `pass19`, `pass20` y `pass22`. Así su contrato no cambia.
- `tutorial_playtest`: el bot del salto con moneda ahora salta y mantiene Espacio
  (antes pulsaba dos veces).
- Contadores nuevos:
  - `player.push_below_count`;
  - `steel.get_push_below_counts()` → [metal, moneda];
  - `steel.is_pushing_below()` y `get_push_below_target()`.
- `coin_brake_count` sigue subiendo con cada Empujar abajo, para que la lección de
  caídas del tutorial lo cuente.

## Textos
- Tutorial: «ACERO» ya no dice «mira arriba». «Cadena» usa Q + W y recuerda que Espacio
  empuja lo de abajo. «Salto con moneda» = salta y mantén Espacio. «Caídas» = empujas
  lo de debajo o una moneda.
- Ayuda F1, aviso de IMPACTO y overlay F3 actualizados.

## Riesgos conocidos (para la próxima sesión con Godot)
1. **Lección «Cadena» del tutorial.** El bot mira a +8°. Con el intent nuevo la elevación
   pasa de unos 8° a unos 27°, así que puede elegir otras farolas. Hay que comprobar
   `tutorial_playtest` y, si falla, ajustar `steel_intent_elevation_degrees`
   (export en el Player).
2. **Saltar y mantener Espacio sin querer.** Gasta una moneda y te lanza hacia arriba.
   Es lo que pide la biblia, pero hay que probarlo con manos humanas. Si molesta, se
   sube `push_below_hold_delay`.
3. **Aterrizar con Espacio mantenido.** Empujar abajo se acaba al tocar el suelo
   (`is_on_floor`).
4. **Equilibrio con el metal.** Si hay un metal anclado debajo, ahora tiene prioridad
   sobre la moneda (S-AC-04). Antes, Espacio en el aire siempre soltaba una moneda.

## Pendiente de la biblia (siguientes pasadas)
- S-AC-02: rueda del ratón para elegir entre los 2–3 mejores y el estado «tachado».
- S-AC-03: arco de trayectoria estimada.
- S-AC-05: bolsa de monedas visible y recoger monedas con Hierro.
- S-AC-06: empujón lateral, freno de capa y picado de Hierro.
- S-HI-01: aterrizaje suave en cornisa al llegar con Hierro (hoy existe la llegada de
  Pass 22) y el péndulo.
- S-AC-08: pausa de impacto, temblor y sonido por masa.
- Cámara (S-CAM), Peltre/Estaño, Zinc/Latón.
