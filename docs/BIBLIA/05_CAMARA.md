# Cámara (S-CAM)

Pilares: P05, P06. Referencias: R01, R04, R18, R19. Problemas: V06–V10.

- **S-CAM-01 — Tercera persona como base**, con cámara de apuntado sobre el hombro solo
  mientras se mantiene el foco (precisión estilo primera persona de Dishonored, R05). Desde el 2026-12-09
  (director): el Foco de combate (clic der.) usa FOV absoluto de 30° y 2,2 m; el Foco de travesía (Ctrl)
  conserva la cámara de travesía (S-AC-02).
- **S-CAM-02 — Encuadre.** Personaje en el tercio inferior izquierdo/derecho, nunca más
  del 12 % del área de pantalla. Distancia base 4,5 m; 7,2 m a toda velocidad. En vuelo la cámara respira: en cada
  empujón sales tú y ella llega después (`docs/INVESTIGACION/09_CAMARA_DE_VUELO.md`).
- **S-CAM-03 — Mirar hacia la trayectoria.** La cámara se orienta suavemente hacia el
  vector velocidad (look-ahead, R18), no hacia el metal empujado. Al subir en vertical,
  la cámara se aleja y se eleva mirando ligeramente hacia abajo: se ve el punto de
  partida y lo que hay alrededor. El jugador puede tomar el control en cualquier momento;
  la autoorientación vuelve tras 1,5 s sin ratón.
- **S-CAM-04 — Velocidad.** FOV vertical de 60° parado a 72° a toda velocidad (curva suave); el viento,
  unos pocos trazos finos en los bordes y la capa dicen lo rápido que vas.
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
| S-CAM-02 | Hecho (31-12): 4,5 m → 7,2 m, 60 → 72° y hombro 0,55 → 1,15 m a la vez, de 8 a 34 m/s; se abre rápido y se cierra despacio. En cada empujón sales tú y la cámara llega después (hasta 2,6 m por detrás). |
| S-CAM-03 | Hecho: autoorientación tras 1 s sin ratón, solo en el aire y nunca mientras quemas Acero o Hierro; vista baja al subir. |
| S-CAM-04 | Hecho (31-12): 60 → 72° verticales; a ras de calle o tejado y a más de 12 m/s baja hasta 0,75 m; se ladea hasta 3°; aterrizar es una bajada corta, sin temblor. Viento que sube con la velocidad y unos pocos trazos finos en los bordes desde 20 m/s. Se rebaja en Opciones, «Movimiento de la cámara al volar». |
| S-CAM-05 | Hecho: colisión con esfera, bruma sin densidad en los primeros 0,6–3,1 m y desvanecido de las mallas pequeñas que tapan. |
| S-CAM-06 | Hecho: anillo de aterrizaje con color por daño. |
| S-CAM-07 | Hecho: vista inclinada −38° en caídas de más de 2 s. |
Detalle: `docs/PASS_23_BIBLIA_ACERO_HIERRO.md` (partes 2 y 3). Interruptor: `bible_camera_override` en CameraRig (−1 = sigue `Player.bible_controls`).

## Pase de demo (2026-12-10)
- Entrada: al cargar, una cámara alta sobre la ciudad baja hasta el jugador en 3,5 s. El juego no se para. Se desactiva con `play_intro` en `main.gd` (las sondas de capturas la apagan).
- Halos de farola: un sprite aditivo por farola (1037) en un solo MultiMesh, el truco de los juegos antiguos en lugar de una luz real por farola. Rota la farola, su halo desaparece; reencendida, vuelve más pequeño. Sin medir en la HD 620.
- Inicio (director, 2026-12-11: «tejado siempre»; sitio nuevo el 2026-12-24): una azotea del Barrio Noble a 17 m, con la Fortaleza Venture delante, las otras fortalezas a los lados y Kredik Shaw detrás. No hay ruta marcada: la ciudad ya tiene anclas de sobra en los tejados.
