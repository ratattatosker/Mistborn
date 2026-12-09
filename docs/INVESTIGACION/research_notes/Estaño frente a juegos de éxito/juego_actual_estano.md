# Estaño: cómo funciona hoy (mediciones, 2026-12-09)

**Cómo se midió.** Sonda propia en el motor real: Godot 4.7.2, renderer Compatibility (OpenGL 3) bajo Xvfb a 1280 × 720, escena `scenes/luthadel.tscn` con guardias, rama de trabajo en el commit 668ef9a. La sonda vive en el scratchpad, no en el repo.

**Advertencia.** El renderizado es por software (llvmpipe). Los recuentos de llamadas de dibujo valen; los tiempos de fotograma no representan la HD 620 y no se dan.

Código: `scripts/metals/tin_controller.gd`, `scripts/perception/tin_silhouette.gdshader`, `scripts/perception/listening_controller.gd`, `scripts/perception/sound_bus.gd`.

## Qué hace al encenderlo (valores del código)

- **Bruma:** densidad ×0,07 (casi desaparece). **Exposición:** ×1,6 (visión nocturna).
- **Siluetas:** marca a todas las personas del grupo `tin_detectable` (transeúntes de prueba y guardias) a ≤ 110 m. Es un `material_overlay` sobre cada pieza del cuerpo, con `depth_test_disabled`:
  - detrás de una pared, relleno sólido azul #008CFF;
  - a la vista, un contorno y un tinte del 18 %.
  - Se refresca cada 0,15 s.
- **Oído:** ×2,4. Con escuchar (F mantenida) se multiplica además ×1,6.
  - Ejemplo, los pasos de un guardia que camina (7 m): 16,8 m con Estaño y 26,9 m con Estaño y escuchar.
  - Su voz (18 m): 43 m con Estaño.
- **Brillos:** viales ×3 y metal de la ciudad ×2,9.
- **Gasto:** 0,4 u/s sobre 100, unos 4 min y 10 s. El Acero y el Hierro, en cambio, no gastan nada hoy.
- **Avivar:** `set_flare(&"tin", true)` lo rechaza (decisión del director). El código conserva un nivel 2 que nunca se alcanza.

## Riesgo (S-ES-03) en la práctica

- **Luz:** el aturdimiento por deslumbramiento solo existe en el nivel 2 (avivar). **Hoy no ocurre nunca.**
- **Ruido** (quemando): aturde 1,0 s si un sonido tiene sonoridad ≥ 35 y está a ≤ sonoridad × 0,25 × oclusión. De los sonidos que hay en el código:

  | Sonido | Sonoridad | ¿Aturde? |
  |---|---|---|
  | Alarma de guardia | 42 | Sí, a ≤ 10,5 m sin muros |
  | Caída de otro desde gran altura | Hasta 40 | Sí, a ≤ 10 m |
  | Caja rota | 30 | No |
  | Moneda | 8–20 | No |
  | Voz | 18 | No |
  | Pasos | 7–15 | No |

  El propio aterrizaje del jugador está excluido.
- **Consecuencia:** el único riesgo real es estar a 10 m de un guardia que da la alarma, y en ese momento ya te han descubierto. Quemar Estaño no tiene ninguna desventaja durante el sigilo.

## Ciudad: siluetas y coste de dibujo

En la ciudad hay 21 personas detectables, 8 de ellas guardias.

| Punto | Personas a ≤ 110 m | Llamadas de dibujo sin Estaño | Con Estaño | Diferencia |
|---|---|---|---|---|
| Plaza | 5 | 64 | 106 | +42 |
| Tejados skaa | 3 | 101 | 132 | +31 |
| Bulevar | 4 | 110 | 142 | +32 |
| Canal | 3 | 69 | 102 | +33 |

- Cada persona revelada añade unas 8–10 llamadas de dibujo: una por pieza del cuerpo, por el `material_overlay`.
- Encender el Estaño también sube el número de objetos dibujados (+19 a +56), porque la bruma deja de tapar.
- El sombreador lee la textura de profundidad (`hint_depth_texture`). En el renderer Compatibility eso puede obligar a copiar la profundidad. Su coste en la HD 620 no se ha medido.

## Lo que se ve (capturas)

`estano_hoy_capturas.png`: arriba, la plaza sin y con Estaño; abajo, los tejados skaa sin y con Estaño.
- Con Estaño, la bruma desaparece del todo: la escena pasa de una bruma gris densa a una noche limpia con las ventanas encendidas. Es la estética del juego la que desaparece.
- Las siluetas a 40–100 m miden unos pocos píxeles. Se ven como un punto azul, no como una figura legible.

## Escuchar y Ctrl

- Escuchar está hoy en F (`listen`), con el movimiento al 45 % y sin correr. Hay un modo de accesibilidad con barrido de 1–5 s y alcance de 10–30 m (`enhanced_listen`).
- El director decidió que escuchar pase a «Ctrl mantenido con Estaño». Ctrl es también el Foco de travesía con Acero o Hierro, y desde la ronda de la rueda pueden arder todos los metales a la vez. Con Acero y Estaño encendidos, Ctrl tiene dos dueños.
- Las huellas de sonido solo se registran mientras se escucha. En 5 s en la plaza sin escuchar no apareció ninguna, ni con Estaño ni sin él.

## Resumen de brechas medidas

1. **Riesgo inerte.** Sin avivar, el deslumbramiento no existe y el aturdimiento por ruido solo llega cuando ya te han descubierto.
2. **Las siluetas lo revelan todo**, a través de paredes y hasta 110 m, sin que nadie haga ruido. Escuchar queda redundante y el Estaño se parece al modo detective de Arkham que Rocksteady tuvo que rebajar (R17).
3. **Sin bruma.** La bruma, que es el pilar visual, desaparece por completo y se puede tener así 4 minutos seguidos con cada frasco.
4. **Siluetas lejanas ilegibles.** A más de 40 m son un punto azul.
5. **Coste de dibujo.** Cada persona revelada añade 8–10 llamadas de dibujo, y el sombreador lee profundidad. En la HD 620 está sin medir.
6. **Ctrl con dos dueños** (Foco de travesía y escuchar) cuando arden a la vez Acero o Hierro y Estaño.
