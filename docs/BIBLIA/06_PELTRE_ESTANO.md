# Peltre y Estaño (S-PE / S-ES)

## Peltre — fuerza, velocidad, aguante y equilibrio
Pilares: P07, P08, P09, P11. Referencias: R11, R20, R21, R22, R23.

- **S-PE-01 — Estado, no botón de daño.** Quemar Peltre es un modo que se mantiene:
  más velocidad de carrera, salto cargado (R11), aguantar golpes, equilibrio perfecto
  en cornisas y vigas, cargar cuerpos/cajas pesadas.
- **S-PE-02 — Riesgo canónico: arrastre de peltre.** Tras quemarlo mucho tiempo, al
  apagarlo o agotarlo llega el cansancio: movimiento lento, tropiezos (R20 al revés:
  Peltre te da el equilibrio que luego pierdes), visión borrosa. El jugador lo ve venir
  con un indicador de fatiga acumulada.
- **S-PE-03 — Aterrizar es una habilidad (R23).** Pulsar en el momento del impacto =
  rodar o aterrizaje heroico sin coste. Fallarlo con Peltre encendido = gasto visible
  mientras ocurre, nunca un «−28» sorpresa (V16, P08). Sin Peltre y desde mucha altura
  = daño.
- **S-PE-04 — Combate.** Golpes que derriban, agarres, romper puertas/cajas; base de
  combate reactivo tipo flujo libre (R21) con contraataques.
  Golpe en picado (traído de S-AC-06): ataque en el aire sobre un enemigo; Peltre + caída = derribo
  (R03, R11). Lo revisa el informe de Peltre.

## Estaño — sentidos
Pilares: P06, P09. Referencias: R17, R24, R25, R26, R32, R40.
> Revisado el 2026-12-09 con `docs/INVESTIGACION/03_ESTANO.md`.

- **S-ES-01 — Ver en la bruma.** Con Estaño la bruma se aclara y la noche se ve (exposición ×1,6). **Cuánta
  bruma queda lo elige el jugador:** deslizador «Bruma con Estaño» de 0 a 1 en Opciones (multiplica la
  densidad de la bruma mientras arde; 0 = sin bruma, 1 = igual que sin Estaño; por defecto 0,07, la
  decisión anterior del director; el canon dice que la bruma sigue ahí, ≈ 0,35). Sustituye al ajuste de
  accesibilidad ×0,35. Las personas a la vista, hasta 60 m, llevan un contorno **blanco cálido (#F2E6C8)**
  con un 18 % de tinte; **nunca a través de paredes** sin escuchar; el azul queda solo para el metal.
  Lectura de la ciudad para planear rutas (P06). Aprobado por el director el 2026-12-09.
- **S-ES-02 — Escuchar (como TLOU2, R25; aprobado por el director el 2026-12-09).** Con Estaño ardiendo, **Ctrl mantenido en el suelo** escucha
  (en el aire, Ctrl es el Foco de travesía). Escuchando: movimiento ×0,45, sin correr; se corta al atacar,
  recibir daño o ser descubierto. A través de paredes aparece solo **quien ha hecho ruido** en los últimos
  2,5 s a ≤ 25 m (opción 10–30 m), máximo 4; al soltar quedan 4 s como eco. Huellas de sonido en la
  posición estimada (con error), como hoy. Gasto: +0,6 u/s sobre los 0,4 u/s del Estaño encendido.
  Accesibilidad: alternar y escucha mejorada (barrido de 1–5 s, tono por altura).
- **S-ES-03 — Riesgo en el mundo, sin avivar (R17, R24).** Quemando: sonoridad ≥ 35 a ≤ sonoridad × 0,25
  aturde 1 s. Escuchando: sonoridad ≥ 25 a ≤ sonoridad × 0,5 aturde 2 s. Una luz fuerte nueva a ≤ 8 m
  que entra en pantalla deslumbra 0,8 s (exposición ×3 → ×1,6) sin quitar el control. Aturdido: sin
  siluetas, oído ×0,2. Enemigos con campana o palos de ruido (canon: el Ahumador contra Vin), con la
  progresión. Opciones: suavizar el destello y el pitido, o quitarlos.
- **S-ES-04 — Avivar: retirado** (director: ningún metal se aviva). El nivel 2 del código se elimina.
- **S-ES-05 — Tu propio ruido (R32).** Con Estaño encendido, cada ruido del jugador dibuja un anillo con su
  radio real para un oído medio; los ruidos ajenos ≥ 25 que oyes, también (máx. 6 anillos).
- **S-ES-06 — Detección (C).** Los enemigos con Bronce notan que quemas Estaño a ≤ 30 m (salvo Cobre) y
  pasan a sospecha.

## Estado de implementación (2026-12-08, Pass 24, ejecutado en Godot 4.7.2: T1–T7 7/7; capturas en `docs/capturas/pass24_peltre_estano_capturas.jpg`; sin probar con una persona)
| Código | Estado |
|---|---|
| S-PE-01 | Hecho: salto cargado (C mantenida en el suelo con Peltre ardiendo, hasta ×1,45, cuesta fatiga). Carrera, aguante y equilibrio ya existían (Pass 19/20). Pendiente: cargar cuerpos y cajas. |
| S-PE-02 | Hecho: barra de fatiga con las marcas de arrastre y de daño; durante el arrastre hay tropiezos con aterrizajes normales, visión borrosa y sin color, y una viñeta que late. |
| S-PE-03 | Hecho, rehecho el 2026-12-08 por decisión del director: **aterrizaje con moneda**. Espacio×2 cuya segunda pulsación cae en los últimos 0,35 s antes de un aterrizaje que dolería: la moneda corta la caída a 5 m/s y ese aterrizaje no hace daño, no gasta Peltre y no hace tropezar, con o sin Peltre. Una sola pulsación no suelta moneda. Círculo de tiempo sobre el anillo (blanco = ahora). La Z ya no hace nada. Sin voltereta. |
| S-PE-04 | Pendiente (pasada de combate, junto con S-AC-07). |
| S-ES-01 a S-ES-06 | Pendiente (revisados el 2026-12-09, `docs/INVESTIGACION/03_ESTANO.md`). Hoy: siluetas a ≤ 110 m a través de paredes; escuchar en F; riesgo por luz solo al avivar (nunca ocurre). |
| S-ES-03 | Hecho: un farol de frente o un ruido fuerte cerca te aturden (blanco o imagen doble, pitido, 1–2 s, inmunidad de 3 s). Pendiente: enemigos que lo usan a propósito. |
Detalle: `docs/PASS_24_BIBLIA_PELTRE_ESTANO.md`.
