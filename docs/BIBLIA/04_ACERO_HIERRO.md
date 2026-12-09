# Acero y Hierro (S-AC / S-HI)

Pilares: P01, P02, P03, P04, P07, P08, P09, P11. Referencias: R01–R10, R13, R14, R30–R34.
Física del vuelo: `docs/MOVIMIENTO_DINAMICO_2026-12-08.md` (sus valores están integrados abajo).

> Revisado el 2026-12-09 con `docs/INVESTIGACION/01_ACERO.md` (medidas, referentes y razones de cada cambio).
> Todos los números son iniciales: se ajustan al jugar. S-HI-01 lo revisará el informe de Hierro.

## S-AC-01 — Física canónica, por golpes, sin volante de cámara
- Fuerza en la línea pecho-del-alomántico ↔ metal. Acero aleja, Hierro acerca. La cámara solo selecciona.
- Cada acción que te mueve es un **golpe**: Q pone tu velocidad en la línea del metal a 15 m/s × alcance,
  anula lo que llevabas en contra, empuja después al 70 % hasta 0,25 s y se agota a 0,8 s. Tope de un golpe
  30 m/s; velocidad total 34 m/s. Gravedad completa en vuelo (15 m/s²).
- Alcance: 35 m para empezar, 42 m para mantener; `range_factor` = 1,0 a 0 m, 0,80 a 10 m, 0,42 a 35 m y
  cae suave a 0 a 42 m (decisión de diseño: un corte seco se siente a tirones, R13).
- Quién se mueve: si la masa del metal (más lo que lo bloquea a ≤ 2 m) ≥ la tuya, te mueves tú; si no, el
  metal. **La protagonista pesa 60 kg** (`HERO_STRENGTH` 2,08 para conservar la aceleración).
- **Guardias:** un empujón a un guardia nunca mueve al jugador (S-AC-12).
- Subir = empujar algo que está debajo; nunca mirar al cielo.

## S-AC-02 — Selección de objetivo visible (P04): modo híbrido
- Travesía (Q, botón lateral 1): solo metales que te mueven. Orden: fijado/rueda (≤ 35 m) → Q · ESTE (retícula
  quieta 0,05 s sobre un metal pesado, radio 0,07) → ranking por intención: smoothstep(alineación)² ×
  alcance × (1 + 0,15 × peso de perfil); se descartan los que se apartan > 45° de la intención y los de
  utilidad < 0,25 → histéresis del 25 % → en el aire, metal en el cono de 35° bajo los pies (≤ 22 m).
- Acción (clic izq.): manda la retícula (S-AC-09, S-AC-10).
- Antes de pulsar: rombo sobre el metal (flecha en el borde si está fuera de pantalla) + **anillo de destino**
  del empuje previsto (colores de S-CAM-06, alfa 0,35). Sin candidato: «SIN METAL» en gris.
- Mantener fija el objetivo hasta soltar. Rueda entre los 3 mejores (caduca a 3 s). Con el Foco, la retícula
  gana siempre.
- Opciones (solo travesía): «Apuntado del Acero: Asistido (por defecto) / Al soltar / Retícula» (aprobado por
  el director el 2026-12-09).
- **Dos Focos con una regla de tiempo (aprobado por el director el 2026-12-09; `01_ACERO.md`, anexos B y D):**
  - **Foco de travesía (Ctrl mantenido):** jugador y mundo a ×0,05 (el jugador ya no va más rápido). Q/E
    preparan un ancla; al soltar Ctrl, la velocidad gira hacia el empuje o el tirón conservando su rapidez,
    más el golpe del ancla (como el Bash de Ori), con un tope que se fija al probar. Sin ancla, no pasa nada.
    En el suelo solo redirige si el ancla te levanta. Sin límite de tiempo.
  - **Foco de combate (clic der. mantenido; opción alternar):** cámara al hombro, FOV absoluto de 30°, 2,2 m,
    sensibilidad × 0,46 (ajustable 50–150 %). Rayo bajo la retícula con zonas del guardia creadas bajo
    demanda; imán en metros por pieza con histéresis; moneda al punto exacto con etiqueta de zona. Solo
    ralentiza en el aire (×0,05). Opción «fijar y ciclar pieza» (botón central y rueda).
- Objetivo no deseado: empuje corregido o cancelado en ≤ 1 s, empuje a > 60° de la intención al pulsar, o
  impacto en algo distinto de lo marcado. Se registra cada pulsación (candidatos y puntuaciones).

## S-AC-03 — Previsualización de resultado
Siempre que hay candidato: línea azul fina al metal + anillo de destino (S-AC-02). Con el Foco: arco de
trayectoria completo (supone 0,6 s de empuje). En la acción: etiqueta de resultado y anillo de ruido
(S-AC-10, S-AC-14).

## S-AC-04 — Moneda bajo los pies (Espacio×2)
- Segunda pulsación de Espacio en ≤ 0,42 s, solo en el aire. Una sola pulsación nunca suelta moneda.
- Desde un salto: golpe de 21 m/s × alcance hacia arriba (+7 m/s horizontales con WASD). Más tarde en el
  aire: rebote de 15 m/s conservando lo horizontal. En los 0,35 s antes de un aterrizaje que dolería:
  aterrizaje con moneda (caída a 5 m/s, sin daño 1,5 s).
- Mantener Espacio da un apoyo del 70 % del peso que se apaga en 1 s; soltar mientras subes duplica la gravedad.
- La moneda sale del pecho hacia abajo (≤ 25° con WASD) hasta 35 m; si no toca nada, no se gasta.
  **Cuesta 1 moneda, se queda en el mundo y suena a 10 m.**
- Una tapa o placa debajo (cono de 35°, ≤ 22 m) la elige Q por intención: subida silenciosa y gratis.

## S-AC-05 — Monedas (recurso)
- 100 al empezar, finitas. Contador «MONEDAS n» siempre visible; «−1» al gastar; también junto a la
  retícula cuando el clic lanzaría una moneda.
- Se gastan al lanzarlas (S-AC-10) o con Espacio×2 (S-AC-04). Se recuperan al pisarlas (0,82 m), al tocarlas
  o al tirar de ellas con Hierro. Nunca vuelven solas.
- Un guardia que va a investigar una moneda se la guarda; la suelta al caer. Cada guardia lleva 5 monedas.
- Máximo 64 monedas sueltas en el mundo; por encima, la más antigua se pierde.

## S-AC-06 — Verbos aéreos del Acero (P02)
| Verbo | Entrada | Efecto |
|---|---|---|
| Cambiar ancla | Q mantenida (engancha al empezar a caer) o pulsación nueva | Golpe en la línea del nuevo metal |
| Rebote con moneda | Espacio×2 en el aire | +15 m/s × alcance hacia arriba; 1 moneda; ruido 10 m |
| Aterrizaje con moneda | Espacio×2 ≤ 0,35 s antes de un golpe que duele | Caída a 5 m/s, sin daño |
| Tapa o placa debajo | Q por intención | Subida silenciosa, sin gastar moneda |
| Trípode | Q mantenida ≥ 0,25 s con metal debajo y 2 alrededor | Subida recta |
| Disparo | Clic izq. (acción) | Moneda (S-AC-10) |
| Aplastar (aplazado) | Clic izq. sobre un guardia debajo | S-AC-12 R5 |
Regla: en cualquier tramo aéreo > 1,5 s debe haber al menos un verbo con objetivo válido (P06).

## S-HI-01 — Hierro como tirón con impulso (R05)
- Conserva el impulso de entrada; llegar a una cornisa = **aterrizaje suave**
  automático (evita el rebote contra la pared criticado en Far Reach).
- Tirar de objetos ligeros los atrae a la mano (desarmar, recoger monedas, viales).
- Tirar de un ancla mientras caes = péndulo (sin cuerda: el tirón cambia la dirección).
- Picado de Hierro (traído de S-AC-06): E sobre un metal bajo y delante convierte altura en velocidad
  horizontal (R03). Lo revisa el informe de Hierro.

## S-AC-07 — Combate con Acero (P11)
Monedas con daño por zona (S-AC-10) y empujones a piezas según masa y sorpresa (S-AC-12). Abrir la guardia
de un escudo y atraer enemigos por pieza son del Hierro de acción (clic der.). El metal que atraviesa un
cuerpo no responde.

## S-AC-08 — Tacto
Pausa de impacto de 2–4 fotogramas al anclar; temblor ligero proporcional a la fuerza;
sonido metálico con tono según la masa del ancla. (La capa que se tensaba se quitó el 2026-12-09.)
Moneda lanzada: gesto de lanzar al aire y empujar (0,08 s), zumbido, impacto por superficie (piedra, metal,
carne, cristal), latigazo de cabeza si salta el casco. «PESADO»: golpe sordo que solo oye el jugador. Sin
ragdolls: reacciones animadas (casco 0,3 s, desarme 0,4 s, trastabillar 0,6 s, muerte 1,2 s).

## S-AC-09 — Entradas del Acero: travesía y acción (esquema E-2, aprobado por el director el 2026-12-09)
Condición del director: cada interacción que en el canon es de Acero debe sentirse como Acero.
- **E-3, aprobado por el director el 2026-12-09 (manda sobre la parte de acción de abajo):**
  - Sin apuntar: Q/E = travesía; el clic izq. no hace nada y la retícula dice «APUNTA · clic der.».
  - Apuntando (clic der. mantenido, Foco de combate): **clic izq. = moneda** al punto exacto, con etiqueta de
    zona (daño por zona, S-AC-10); **Q/E = empujar o atraer la pieza apuntada**. Si no hay pieza: «SIN METAL»,
    nunca travesía.
  - Apuntar se mantiene por defecto; opción «alternar». Preajuste «moneda en F» (el clic izq. empuja siempre;
    F mantenida = arco, soltar = lanzar, X = cancelar) para quien no quiera acordes.
  - La regla «metal = empujón; carne, cristal o superficie = moneda» de abajo queda **retirada**.
  - Mando (a probar): LT apunta, RT moneda, RB/LB empujar y atraer.
- **Travesía** (`steel_push`: Q, botón lateral 1; mando RB): solo metales que te moverían a ti: anclas
  (perfil ANCHOR) y monedas, tapas u objetos bajo los pies (cono de 35°, ≤ 22 m) o bloqueados en la
  dirección del empuje. Nunca personas ni cristales. Selección por intención (S-AC-02).
- **Acción** (`steel_act`: clic izq.; mando RT): metal de personas (CHARACTER), objetos sueltos que se
  moverían (PROJECTILE, SMALL_OBJECT) y cristales de lámpara. Manda la retícula (radio 0,07; imán 0,03 a
  cabezas y cristales). Sobre **metal de un enemigo = empujón directo** (S-AC-12); sobre **carne, cristal
  o superficie = moneda** (S-AC-10).
- Un metal está en una sola lista en cada instante: lo decide la regla de quién se mueve (S-AC-01).
- **Los clics nunca mueven al jugador.** Objeto bloqueado: «TOPE», sin efecto. Clic sobre un ancla:
  «ANCLA · Q», sin moneda. Nada a ≤ 35 m: «LEJOS», sin moneda.
- Hierro, igual: travesía con E, botón lateral 2 o LB; acción con clic der. o LT (informe de Hierro).
- Shift = correr (mantener o alternar). Ctrl = Foco (mantener o alternar; mando R3); con él, la retícula
  manda también en la travesía. Ningún verbo pide dos teclas a la vez. Q + E a la vez: desactivado.
  Travesía y acción a la vez (volar con Q y lanzar con el clic): permitido.
- Mando (a probar): RT/LT acción, RB/LB travesía, A ×2 moneda bajo los pies, R3 Foco, cruceta arriba
  fijar, cruceta izq. y der. ciclo, L3 correr. Ayuda al apuntado de la acción: imán 0,07 y cámara un 30 %
  más lenta sobre el objetivo.
- Opciones: preajuste «Travesía en los clics», que intercambia los dos pares (las listas van con la
  acción, no con la tecla). El HUD enseña siempre la tecla remapeada.
- E-1 (Shift + clic) queda descartada (director, 2026-12-09).

## S-AC-10 — Moneda lanzada
- Línea recta a 60 m/s, alcance 35 m (más lejos: «LEJOS», no sale). Imán de 0,03 de pantalla a cabezas y
  cristales. Sale ≤ 0,08 s tras pulsar el clic izq. (acción).
- Vida del guardia humano 100; daño 40 (≤ 15 m) → 30 (35 m). Cabeza descubierta ×4 = muerte silenciosa
  (ruido del cuerpo 6 m). Casco: salta, aturdido 2,0 s; otra moneda a la cabeza mata. Torso sin coraza ×1
  (trastabilla 0,6 s y grita). Coraza o escudo ×0 (rebota; la coraza hace trastabillar 0,3 s). Brazo ×0,5
  (mano armada: suelta el arma). Pierna ×0,75 y cae 1,5 s.
- Cadáver: se queda; un guardia que lo ve (≤ 20 m con luz, ≤ 8 m a oscuras) da la alarma (42 m).
- Ruido del impacto: piedra/teja 12 m, metal 18 m, madera/tela/carne 6 m, cristal 15 m; gesto 3 m.
- Desbloqueables: puñado (se elige en la rueda de metales: 5 monedas, abanico 8°), monedas envueltas en
  tela (ruido ×0,4).

## S-AC-11 — Lámparas
- El cristal de farolas y faroles de pared es objetivo de la acción (clic izq.: una moneda lo rompe). El
  farol metálico sigue siendo ancla de la travesía (Q: vuelo). Q nunca rompe una lámpara; el clic nunca te lanza.
- Roto: sin luz, sin emisivo, sin bonus de visibilidad; ruido de cristal 15 m.
- Quien lo oye investiga la lámpara; si vio el lanzamiento, investiga al jugador.
- El primer guardia que llega cuelga su farol en 6 s: la lámpara vuelve con 6 m de radio (antes 10) el resto
  de la noche, una sola vez. Si lo eliminan antes, queda apagada.
- Cada lámpara pinta en el suelo un charco de luz nítido del mismo radio que su regla de visibilidad.
- Sin luces dinámicas nuevas: siguen siendo las 8 que siguen a las lámparas cercanas.

## S-AC-12 — Masa, piezas y tipos de enemigo
- Protagonista 60 kg. Masa de juego: Vigía 55, Soldado de la Guarnición 90, Guardia pesado 120, Matón de
  Peltre 95, Matanieblas 70 (sin metal), Obligador 65 (sin metal); Inquisidor: jefe, clavos no empujables.
- R1: una pieza puesta o sujeta pesa lo que el guardia; si está desprevenido (alerta < 0,5 y sin verte en 3 s)
  casco, arma de mano y farol cuentan solos. Coraza y escudo, siempre con el guardia.
- R2: más ligero que 60 kg → golpe de 10 m/s × alcance (derribo ≥ 5 m/s, sin arrastre al mantener); igual o
  más pesado → nada, avisado antes con «PESADO» tachado.
- R3: un empujón a un guardia nunca mueve al jugador; un guardia ligero con pared a ≤ 2 m cae derribado 2,5 s.
- R4: guardia ligero a ≤ 1,5 m de un borde con caída > 4 m se cae (> 8 m: muere).
- R5 (**aprobado por el director el 2026-12-09, solo contra la familia con mucho metal**): Aplastar. En el aire,
  apuntando, Q sobre la coraza o el casco de un guardia debajo (≤ 10 m, ≤ 45° de la vertical):
  él derribado 2,5 s con grito; tú no recibes golpe (los clics no mueven al jugador, S-AC-09). Si se quiere
  el golpe canónico de +12 m/s hacia arriba, es la única excepción a esa regla, con etiqueta «APLASTAR».
- Tabla completa por tipo y pieza: `docs/INVESTIGACION/01_ACERO.md`, §4.
- **Aprobado por el director (2026-12-09, canon):** tres familias por metal. Con mucho metal (guardia
  de puerta, de casa noble, Inquisidor): casco, coraza, arma, hebilla y bolsa. Con poco metal (alomántico
  de una casa, skaa armado): solo la bolsa de monedas a la cintura o la espada. Sin metal (cazanieblas,
  obligador): ninguna diana, e invisibles a la vista del Acero. Los clavos nunca son diana. Aplastar, solo
  sobre la familia con mucho metal. Ver `01_ACERO.md`, anexo C.
- Desbloqueable: «Empujón firme» (piezas solas aunque esté alerta).

## S-AC-13 — Tapas de alcantarilla y densidad de metal
- Tapa: disco de hierro de 0,9 m a ras de suelo, ancla fija que nunca se levanta. Empujarla no suena a
  moneda (solo el impulso, 4 m).
- Colocación: cruces, cada 25–30 m en calles largas, 2–4 por plaza, ≥ 1 por 30 × 30 m en los huecos medidos;
  a ≥ 10 m de toda farola; a 12–20 m de los puestos, fuera de su vista. Sin tapas en jardines de mansiones.
- Objetivo (sonda `probe_city`): calles sin ancla visible ≤ 5 % (hoy 15,7 %); tapa a ≤ 30 m en ≥ 95 % de la
  calle; cono de 35° a +8 m ≥ 20 % en rutas marcadas (hoy 3,1 %). Estimación: ~350 tapas.

## S-AC-14 — Ruido y sigilo del Acero
- Agachado o con el Foco, el clic de acción pinta el anillo de ruido en el punto de impacto con el radio
  real (ruido × oído medio); al chocar, el anillo se expande 0,4 s.
- Lanzamiento visto (guardia con línea de visión al jugador, en su cono, ≤ 25 m): el ruido se atribuye al
  jugador, no al impacto.
- El guardia que investiga recoge la moneda. La distracción es para guardias; atraer skaa será otra acción.
- Fuera del Acero: posarse (Hierro), derribo silencioso (Peltre), escuchar (Estaño).

## Estado de implementación (2026-12-08, Pass 23; filas S-AC revisadas el 2026-12-09 con `docs/INVESTIGACION/01_ACERO.md`; ejecutado en Godot 4.7.2: B1–B12 12/12; sin probar con una persona)
| Código | Estado |
|---|---|
| S-AC-01 | Hecho: el intent no depende de la inclinación de la cámara (elevación fija + ±15°). |
| S-AC-02 | Parcial: hay intención, rueda, LEJOS/TAPADO y objetivo fijo. La ponderación 40/30/20/10 nunca existió; faltan el anillo de destino, el umbral y las listas por entrada. |
| S-AC-03 | Hecho: línea fina, TÚ/METAL, arco de trayectoria con Foco. |
| S-AC-04 | Hecho con Espacio×2 (MOVIMIENTO_DINAMICO). Pendiente: la moneda cuesta y se queda en el mundo. |
| S-AC-05 | Parcial: 100 monedas en el código, pero la del Espacio×2 vuelve a la bolsa a los 0,6 s. |
| S-AC-06 | Freno de capa **retirado** (director, 2026-12-08: la capa de bruma es solo visual). Agacharse va en C. Empujón lateral y picado de Hierro ya los cubren la intención y la física. |
| S-AC-07 | Parcial: empujar la armadura derriba (guardia de 70 kg, una sola pieza). Pendiente: S-AC-10 y S-AC-12. |
| S-AC-08 | Hecho: pausa de impacto, temblor, clang por masa y zumbido mientras actúa. La capa procedural se **eliminó** (director, 2026-12-09). |
| S-AC-09 a S-AC-14 | Pendiente. |
| S-HI-01 | Cubierto por la llegada de Pass 22 y la física; sin código nuevo. |
Detalle: `docs/PASS_23_BIBLIA_ACERO_HIERRO.md`. Interruptor: `Player.bible_controls`.
