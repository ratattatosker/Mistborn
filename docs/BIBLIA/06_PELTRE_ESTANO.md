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
Pilares: P06, P09. Referencias: R17, R24, R25, R26.

- **S-ES-01 — Ver a través de la bruma.** Con Estaño la bruma se aclara (canon) y se ven
  detalles lejanos: lectura de la ciudad para planear rutas (P06).
- **S-ES-02 — Oír.** Pasos, latidos, conversaciones lejanas; dirección del sonido
  como marcas difusas (no siluetas perfectas), estilo modo escucha (R25).
- **S-ES-03 — Riesgo en el mundo, no temporizador (R17).** Una luz intensa (farol
  destapado, relámpago, fuego) o un ruido fuerte (campana, grito, explosión) aturde
  al jugador con Estaño avivado: blanco/pitido 1–2 s (R24). Los enemigos que lo saben
  (cazadores de alománticos) lo usan contra ti.
- **S-ES-04 — Avivar** amplía alcance a costa de reserva y mayor vulnerabilidad al
  aturdimiento.

## Estado de implementación (2026-12-08, Pass 24, ejecutado en Godot 4.7.2: T1–T7 7/7; capturas en `docs/capturas/pass24_peltre_estano_capturas.jpg`; sin probar con una persona)
| Código | Estado |
|---|---|
| S-PE-01 | Hecho: salto cargado (C mantenida en el suelo con Peltre ardiendo, hasta ×1,45, cuesta fatiga). Carrera, aguante y equilibrio ya existían (Pass 19/20). Pendiente: cargar cuerpos y cajas. |
| S-PE-02 | Hecho: barra de fatiga con las marcas de arrastre y de daño; durante el arrastre hay tropiezos con aterrizajes normales, visión borrosa y sin color, y una viñeta que late. |
| S-PE-03 | Hecho, rehecho el 2026-12-08 por decisión del director: **aterrizaje con moneda**. Espacio×2 cuya segunda pulsación cae en los últimos 0,35 s antes de un aterrizaje que dolería: la moneda corta la caída a 5 m/s y ese aterrizaje no hace daño, no gasta Peltre y no hace tropezar, con o sin Peltre. Una sola pulsación no suelta moneda. Círculo de tiempo sobre el anillo (blanco = ahora). La Z ya no hace nada. Sin voltereta. |
| S-PE-04 | Pendiente (pasada de combate, junto con S-AC-07). |
| S-ES-01 / S-ES-02 | Ya cubiertos en Pass 20 (bruma, siluetas, escucha). |
| S-ES-03 | Hecho: un farol de frente o un ruido fuerte cerca te aturden (blanco o imagen doble, pitido, 1–2 s, inmunidad de 3 s). Pendiente: enemigos que lo usan a propósito. |
| S-ES-04 | Hecho: avivar aturde con más facilidad y desde más lejos que quemar. |
Detalle: `docs/PASS_24_BIBLIA_PELTRE_ESTANO.md`.
