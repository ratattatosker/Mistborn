# Hierro: cómo funciona hoy (mediciones, 2026-12-09)

Sonda propia en el motor real (Godot 4.7.2 sin pantalla, física a 60 Hz), sobre la rama de trabajo en el commit 862c831. La sonda vive en el scratchpad, no en el repo. Hereda los ayudantes de `tests/pass22_movement_playtest.gd` y fija el objetivo con `_lock`, como hacen las pruebas de regresión.

Código medido: `scripts/metals/iron_controller.gd` y `scripts/allomancy/allomantic_force_model.gd`.

## Parámetros de hoy

- Tirón radial («CANONICAL RADIAL PULL»), con fuerza `HERO_STRENGTH = 2,6`.
- Alcance para empezar: 35 m. Se mantiene hasta 42 m (`HOLD_RANGE`), con la fuerza desvaneciéndose a partir de 35 m.
- Golpe inicial: `iron_kick_speed = 12 m/s × range_factor(distancia)`. El factor de distancia va de 1,0 a 0,42.
- Atenuación cerca del ancla: la fuerza cae entre 3,2 m y 0,9 m. Si la superficie lo permite, a 2,6 m empieza la subida.
- Re-armado al mantener la tecla: cada 0,1 s busca un objetivo nuevo si no hay ninguno.
- Acero y Hierro a la vez: cada uno al 60 % (`dual_key_share 0.6`).
- Gasto: Acero y Hierro tienen hoy `burn_rate 0` e `infinite: true`, así que no consumen nada.
- Teclas: E, clic derecho y botón 2 del ratón (`iron_pull`).

## Tirar de un ancla fija (jugador en el suelo, ancla 10 m más alta)

| Distancia horizontal | Llega (≤ 2,6 m) | Velocidad máx. | Resultado |
|---|---|---|---|
| 16 m | 0,92 s | 25,8 m/s | Sin plataforma: se queda colgado bajo el ancla mientras se mantiene la tecla (y = 8,4 m) |
| 24 m | 1,20 s | 25,9 m/s | Igual (y = 8,5 m) |
| 32 m | 1,51 s | 25,9 m/s | Igual (y = 8,6 m) |
| 16 m, con plataforma de 1 × 1 m | 0,92 s | 25,8 m/s | Sube encima y queda de pie; el Hierro se apaga solo a los 0,95 s |
| 16 m, ancla a 2 m de altura con plataforma | 0,77 s | 25,9 m/s | Sube encima |

- La velocidad máxima es la misma a cualquier distancia (unos 26 m/s, el tope suave del modelo). Solo cambia el tiempo de viaje.
- **Ancla fijada fuera de la pantalla:** con el ancla 8 m delante y 10 m arriba (51° sobre el horizonte) y la cámara mirando 10° hacia arriba, el Hierro se apaga a los 0,11 s y no hace nada. No da ningún aviso ni dice por qué (`blocked_reason` vacío). Si se mira a 45°, funciona: llega en 0,64 s.

## En el aire

- **Entrar cayendo:** el jugador cae a −15 m/s, avanza a 5 m/s y tira de un ancla 20 m por delante y 5 m más baja. A los 0,3 s, la velocidad vertical sigue en −14,2 m/s y la de avance ha subido a 20,9 m/s. El Hierro **conserva la velocidad de entrada** y suma el tirón. En el aire no hay un golpe instantáneo apreciable: en 2 fotogramas el avance solo pasa de 5 a 6,6 m/s.
- **No hay péndulo:**
  - Con 12 m/s laterales y el ancla a 18 m, arriba y delante, la velocidad hacia el ancla sube de 9 a 24 m/s.
  - La velocidad lateral baja de 11 a 6,5 m/s y al final a 2,6 m/s.
  - El jugador acaba en el ancla en línea casi recta, sin trazar un arco.
- Tirar hacia algo que no está en la dirección de la cámara (por ejemplo, un ancla al costado mientras se cae) obliga a girar la cámara antes. Ver «ancla fijada fuera de la pantalla».

## Tirar de un guardia (coraza, 75 kg, perfil CHARACTER)

| Distancia | Tecla mantenida | Queda a | Velocidad máx. del guardia | Resultado |
|---|---|---|---|---|
| 6 m | 0,4 s | 0,6 m | 11,1 m/s | Derribado, aturdido |
| 12 m | 0,4 s | 6,0 m | 8,8 m/s | Derribado, aturdido |
| 20 m | 0,4 s | 17,4 m | 6,0 m/s | Derribado, aturdido |
| 12 m | 1,5 s | 0,6 m | 15,9 m/s | Derribado; al levantarse pasa a **combate** |

- Un toque de 0,4 s ya derriba siempre, a cualquier distancia. El jugador nunca se mueve: el guardia siempre pesa menos.
- Mantener la tecla trae al guardia hasta los pies del jugador. Es la queja del director: arrastrar al guardia entero.

## Tirar de objetos ligeros

- **Lingote de 6 kg (cuerpo rígido, como el del tutorial):**
  - A 10 m, llega a 1,6 m del jugador en 0,30 s con un pico de **58,7 m/s**. Pasa a través del jugador, se aleja hasta 9,9 m y vuelve. Tarda 1 s en quedarse a 1,0 m.
  - A 20 m: pico de **84,6 m/s**. Oscila como un yoyó durante los 2,5 s de la medición (entre 2,4 y 18,4 m) y nunca se queda en la mano.
  - El jugador se desplaza entre 0,4 y 0,9 m.
  - No hay «atrapar en la mano» ni límite de velocidad para lo que viene hacia ti.
- **Objetos «SMALL_OBJECT» del mundo** (`main.gd`, `_add_target_box`): todos llevan un `StaticBody3D`. Por eso su masa efectiva es la estática (1 000 000) y tirar de ellos **mueve al jugador**, no al objeto (9,2 m de desplazamiento a 10 m). Son anclas disfrazadas.
- **Moneda suelta a 10 m:** llega y se recoge en 0,33 s. Pasa por la recogida automática al contacto: no hay animación de atraparla.

## Resumen de brechas medidas

1. No hay péndulo: el tirón en el aire es siempre una línea recta.
2. Un ancla fuera de la pantalla falla en silencio.
3. Los objetos ligeros vuelven a 60–85 m/s, atraviesan al jugador y oscilan. No hay atrapada.
4. Los «objetos pequeños» del mundo son estáticos: tirar de ellos te mueve a ti.
5. Un toque derriba a cualquier guardia, y mantenerlo lo arrastra hasta tus pies.
6. Sin plataforma, el jugador queda colgado bajo el ancla, sin postura de colgarse ni de posarse.
7. Hierro no gasta nada (`burn_rate 0`), en contra de la decisión de la rueda (encendido = gasto bajo; uso = algo más).
