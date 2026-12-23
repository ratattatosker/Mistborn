# Checklist de validación de cada build (Q-xx)

Grabar 2–3 minutos de juego (como el vídeo de 2026-12-07) y revisar.

## Prioridad A (bloquea avanzar)
- **Q-A01** Ningún tramo aéreo > 1,5 s sin un verbo útil disponible (P02).
- **Q-A02** Ninguna acción vertical exige mirar > 15° hacia arriba (P01).
- **Q-A03** Cero fotogramas negros o con la cámara dentro de geometría (S-CAM-05).
- **Q-A04** El objetivo de Acero/Hierro se ve antes de pulsar y no cambia al mantener (S-AC-02),
  y el anillo de destino del empuje se ve antes de pulsar; en la acción, la etiqueta de resultado.
- **Q-A05** Nunca más de una instrucción de teclas en pantalla (S-UI-01).
- **Q-A06** Ningún coste de recurso sin aviso previo (P08).
- **Q-A07** Menos de 1 objetivo no deseado por minuto con Acero (registro de pulsaciones; definición en S-AC-02).
- **Q-A08** Con Estaño y sin escuchar, nadie se ve a través de una pared; escuchando, como mucho 4 y solo quien hizo
  ruido en los últimos 2,5 s (S-ES-01, S-ES-02).
- **Q-A09** Ni arrastre ni derrumbe del Peltre: tras 60 s corriendo con Peltre, al apagarlo, la carrera sigue a ≥ 7,4 m/s (S-PE-02).
- **Q-A10** Ninguna tecla tiene más de dos significados ni cambia según el metal elegido; Ctrl nunca aviva (S-UI-07).
- **Q-A11** Todas las acciones del jugador se pueden reasignar en teclado y mando, y los avisos muestran la tecla nueva (S-UI-08).

## Prioridad B
- **Q-B01** El personaje ocupa < 12 % de la pantalla durante el vuelo (S-CAM-02).
- **Q-B02** El FOV/distancia cambian con la velocidad de forma suave (S-CAM-04).
- **Q-B03** Hay pose distinta para empujar, tirar, caer, frenar y aterrizar (P07).
- **Q-B04** Desde un tejado se identifican suelo, altura y 3 metales útiles (P06).
- **Q-B05** Encadenar 4 anclas seguidas conserva ≥ 80 % de la velocidad (P03).
- **Q-B06** El anillo de ruido de la moneda coincide (±1 m) con el radio al que la oye un guardia de oído medio (S-AC-14).
- **Q-B07** Ningún clic de acción, incluido el empujón a un guardia, mueve al jugador fuera de una pelea (S-AC-09, S-AC-12 R3) ni al pasar de lado sobre un guardia (R5).
- **Q-B08** Distracciones limpias ≥ 80 %: tras una moneda de distracción, el guardia que la oye va al punto de
  impacto en ≤ 3 s sin sospechar del jugador (S-AC-14; aprobada por el director el 2026-12-09).
- **Q-B09** Llegadas silenciosas ≥ 90 %: tirones a un posadero que llegan a ≤ 4 m/s sin ruido de golpe (S-HI-01;
  aprobada por el director el 2026-12-09).
- **Q-B10** Captura ≥ 95 %: lo atraído llega a la mano y nunca atraviesa al jugador, sin superar su tope por masa
  (S-HI-04; aprobada por el director el 2026-12-09).
- **Q-B11** Ctrl con Estaño escucha en el suelo y es el Foco en el aire; ningún Ctrl se suelta en < 0,3 s para repetirlo
  porque hizo lo que no se quería (S-ES-02).
- **Q-B12** Escucha dosificada: entre el 10 % y el 30 % del tiempo en zona vigilada se pasa escuchando (S-ES-02).
- **Q-B13** Guardias localizados (en contorno o escucha) antes de que vean al jugador ≥ 70 % (S-ES-01, S-ES-02).
- **Q-B14** Al alcance máximo del contorno (60 m) una persona mide ≥ 16 px de alto a 720p (S-ES-01).
  Las tres, aprobadas por el director el 2026-12-09.
- **Q-B15** Un estrangulamiento con Peltre sobre un guardia desprevenido a ≤ 2 m termina en ≤ 1,2 s y ningún guardia
  sin línea de visión pasa a alerta (S-PE-05).
- **Q-B16** Derribos limpios ≥ 85 %: ningún guardia pasa a alerta en los 10 s siguientes (S-PE-05).
- **Q-B17** Al menos el 60 % de las alertas acaban en huida y no en pelea (S-PE-04).
  Las dos, aprobadas por el director el 2026-12-09.
- **Q-B18** Primer uso correcto ≥ 80 %: en el tutorial, el primer intento de cada verbo hace lo que pedía la instrucción (S-UI-07).
  Q-A11 (reasignación al 100 %) y Q-B18, aprobadas por el director el 2026-12-09.

## Medidas del vídeo de 2026-12-07 (punto de partida)
Aire sin decisión ≈ 19 %; pantalla negra ≈ 5 %; instrucciones simultáneas hasta 3;
mirada vertical requerida en Acero: sí. Objetivo de la siguiente build: 0 % / 0 % / 1 / no.
