# Cámara (S-CAM)

Pilares: P05, P06. Referencias: R01, R04, R18, R19. Problemas: V06–V10.

- **S-CAM-01 — Tercera persona como base**, con cámara de apuntado sobre el hombro solo
  mientras se mantiene el foco (precisión estilo primera persona de Dishonored, R05). Desde el 2026-12-09
  (director): el Foco de combate (clic der.) usa FOV absoluto de 30° y 2,2 m; el Foco de travesía (Ctrl)
  conserva la cámara de travesía (S-AC-02).
- **S-CAM-02 — Encuadre.** Personaje en el tercio inferior izquierdo/derecho, nunca más
  del 12 % del área de pantalla. Distancia base 4,5 m; 7–9 m a alta velocidad.
- **S-CAM-03 — Mirar hacia la trayectoria.** La cámara se orienta suavemente hacia el
  vector velocidad (look-ahead, R18), no hacia el metal empujado. Al subir en vertical,
  la cámara se aleja y se eleva mirando ligeramente hacia abajo: se ve el punto de
  partida y lo que hay alrededor. El jugador puede tomar el control en cualquier momento;
  la autoorientación vuelve tras 1,5 s sin ratón.
- **S-CAM-04 — Velocidad.** FOV 70° parado → 85–90° a velocidad máxima (curva suave);
  partículas de bruma que pasan cerca (parallax) y viento como indicadores (la capa se quitó el 2026-12-09).
  Nunca cambiar FOV de golpe.
- **S-CAM-05 — Nunca negro.** Colisión de cámara con esfera + desvanecido de
  geometría que tapa; la bruma se calcula con densidad limitada cerca de la cámara.
  Cualquier fotograma negro es un fallo A (Q-A03).
- **S-CAM-06 — Marcador de aterrizaje (R12).** En el aire, círculo en el suelo bajo la
  trayectoria prevista, con color según la gravedad del impacto (blanco: sin daño;
  naranja: necesitas Peltre o frenar).
- **S-CAM-07 — Caídas largas.** Si la caída supera 2 s, la cámara se inclina 30–45°
  hacia delante (no cenital) para mostrar el destino y los metales disponibles.

## Estado de implementación (2026-12-08, Pass 23, ejecutado en Godot 4.7.2; capturas en `docs/capturas/pass23_biblia_capturas.jpg`; sin probar con una persona)
| Código | Estado |
|---|---|
| S-CAM-01 | Hecho: tercera persona y cámara al hombro (2,4 m) mientras se mantiene el Foco. |
| S-CAM-02 | Hecho: 4,5 m → 7,5 m con la velocidad. |
| S-CAM-03 | Hecho: autoorientación tras 1,5 s sin ratón (solo en el aire) y vista baja al subir. |
| S-CAM-04 | Hecho: FOV suave (valores verticales de Pass 15, 60→67° ≈ 91→99° horizontales, por comodidad), viento que sube con la velocidad y motas de bruma que pasan (parallax). |
| S-CAM-05 | Hecho: colisión con esfera, bruma sin densidad en los primeros 0,6–3,1 m y desvanecido de las mallas pequeñas que tapan. |
| S-CAM-06 | Hecho: anillo de aterrizaje con color por daño. |
| S-CAM-07 | Hecho: vista inclinada −38° en caídas de más de 2 s. |
Detalle: `docs/PASS_23_BIBLIA_ACERO_HIERRO.md` (partes 2 y 3). Interruptor: `bible_camera_override` en CameraRig (−1 = sigue `Player.bible_controls`).

## Pase de demo (2026-12-10)
- Entrada: al cargar, una cámara alta sobre la ciudad baja hasta el jugador en 3,5 s. El juego no se para. Se desactiva con `play_intro` en `main.gd` (las sondas de capturas la apagan).
- Halos de farola: un sprite aditivo por farola (1037) en un solo MultiMesh, el truco de los juegos antiguos en lugar de una luz real por farola. Rota la farola, su halo desaparece; reencendida, vuelve más pequeño. Sin medir en la HD 620.
- Inicio (director, 2026-12-11: «tejado siempre»): la partida empieza en un tejado a dos aguas a 13 m, al sur de la plaza (50, 13,4, 139), mirando al sur: tejados, chimeneas y una calle con farol y ventanas encendidas. La vista al norte era una pared. El refugio y las placas de lanzamiento de la plaza no se mueven. No hay ruta marcada: la ciudad ya tiene anclas de sobra en los tejados.
