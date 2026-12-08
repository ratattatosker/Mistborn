# Cámara (S-CAM)

Pilares: P05, P06. Referencias: R01, R04, R18, R19. Problemas: V06–V10.

- **S-CAM-01 — Tercera persona como base**, con cámara de apuntado sobre el hombro solo
  mientras se mantiene el foco (precisión estilo primera persona de Dishonored, R05).
- **S-CAM-02 — Encuadre.** Personaje en el tercio inferior izquierdo/derecho, nunca más
  del 12 % del área de pantalla. Distancia base 4,5 m; 7–9 m a alta velocidad.
- **S-CAM-03 — Mirar hacia la trayectoria.** La cámara se orienta suavemente hacia el
  vector velocidad (look-ahead, R18), no hacia el metal empujado. Al subir en vertical,
  la cámara se aleja y se eleva mirando ligeramente hacia abajo: se ve el punto de
  partida y lo que hay alrededor. El jugador puede tomar el control en cualquier momento;
  la autoorientación vuelve tras 1,5 s sin ratón.
- **S-CAM-04 — Velocidad.** FOV 70° parado → 85–90° a velocidad máxima (curva suave);
  partículas de bruma que pasan cerca (parallax), viento y capa como indicadores.
  Nunca cambiar FOV de golpe.
- **S-CAM-05 — Nunca negro.** Colisión de cámara con esfera + desvanecido de
  geometría que tapa; la bruma se calcula con densidad limitada cerca de la cámara.
  Cualquier fotograma negro es un fallo A (Q-A03).
- **S-CAM-06 — Marcador de aterrizaje (R12).** En el aire, círculo en el suelo bajo la
  trayectoria prevista, con color según la gravedad del impacto (blanco: sin daño;
  naranja: necesitas Peltre o frenar).
- **S-CAM-07 — Caídas largas.** Si la caída supera 2 s, la cámara se inclina 30–45°
  hacia delante (no cenital) para mostrar el destino y los metales disponibles.
