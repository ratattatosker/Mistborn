# Acero y Hierro (S-AC / S-HI)

Pilares: P01, P02, P03, P04, P07, P08, P09, P11. Referencias: R01–R10, R13, R14, R30–R34.
Física del vuelo: `docs/MOVIMIENTO_DINAMICO_2026-12-08.md` (sus valores están integrados abajo).

> Revisado el 2026-12-09 con `docs/INVESTIGACION/01_ACERO.md` (medidas, referentes y razones de cada cambio).
> Revisado el 2026-12-09 con `docs/INVESTIGACION/02_HIERRO.md` (S-HI-01 a S-HI-07).
> Todos los números son iniciales: se ajustan al jugar.

## S-AC-01 — Física canónica, por golpes, sin volante de cámara
- Fuerza en la línea pecho-del-alomántico ↔ metal. Acero aleja, Hierro acerca. La cámara solo selecciona.
- **Caer y rebotar (director 2026-12-23).** Un metal debajo de ti no te empuja: te devuelve la caída hacia donde
  pides. La salida es la mayor de dos: 21 m/s, o el 80 % de lo que caías convertido en subida y carrera. Vale entera
  hasta 11 m del metal y nada a 29 m, y crece con lo descansado que esté el empuje (0,8 s): machacar Q no sirve.
- **Golpe justo:** Q en el último cuarto de segundo antes de pasar el metal o tocar el suelo, cayendo a 7 m/s o más y
  sin haber pulsado en 0,45 s. Devuelve el 95 % y suma 4 m/s de subida y 4 de carrera; seguidos, suben el tope de 32 a 40 m/s.
- **Q mantenida** cae contigo y rebota sola en el momento, sin premio. Donde no hay metal gasta una moneda.
- **Arco de vuelo:** gravedad × 1,0 al subir, × 0,8 arriba, × 1,6 al caer y × 2,4 en picado (C). Aterrizar duele por
  la altura de la que vienes, no por esa caída más pesada.
- Un metal a tu lado sigue dando un golpe en su línea: 15 m/s × alcance, 70 % hasta 0,25 s, agotado a 0,8 s.
- **Alcance blando (director 2026-12-23).** Toda la fuerza hasta 50 m. De 50 a 62 m el metal aún se coge, pero el hilo
  tiembla y tira flojo; lo ya cogido se suelta a 66 m. `range_factor` = 1,0 a 0 m y 0,42 a 50 m, y de ahí cae a 0.
- **El metal grande llega más lejos.** Agujas y piezas de mucho hierro se sienten a × 1,5 (hasta 93 m). De lo alto y
  estrecho se coge la parte a la vista más cercana a la mira.
- Quién se mueve: si la masa del metal (más lo que lo bloquea a ≤ 2 m) ≥ la tuya, te mueves tú; si no, el
  metal. **La protagonista pesa 60 kg** (`HERO_STRENGTH` 2,08 para conservar la aceleración).
- **Guardias:** un empujón a un guardia no te mueve, salvo en dos casos (director 2026-12-23): si caes sobre él rebotas
  como en un farol, y peleando sales despedido hacia donde digan tus teclas (S-AC-12 R3 y R5).
- Subir = empujar algo que está debajo; nunca mirar al cielo.

## S-AC-02 — Selección de objetivo visible (P04): modo híbrido
- Travesía (Q, botón lateral 1): solo metales que te mueven. Orden: fijado/rueda (≤ 35 m) → Q · ESTE (retícula
  quieta 0,05 s sobre un metal pesado, radio 0,07) → ranking por intención: smoothstep(alineación)² ×
  alcance × (1 + 0,15 × peso de perfil); se descartan los que se apartan > 45° de la intención y los de
  utilidad < 0,25 → histéresis del 25 % → en el aire, metal en el cono de 35° bajo los pies (≤ 22 m).
- Acción (clic izq.): manda la retícula (S-AC-09, S-AC-10).
- Antes de pulsar: rombo sobre el metal (flecha en el borde si está fuera de pantalla) + **anillo de destino**
  del empuje previsto (colores de S-CAM-06, alfa 0,35). Sin candidato: «SIN METAL» en gris.
- Mantener fija el objetivo hasta soltar. Con el Foco, la retícula gana siempre. La rueda del ratón ya no cambia de
  metal: cambia de pareja, Acero y Hierro o Latón y Cinc (director 2026-12-23, S-ZI-06).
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
- **Un golpe seco (director 2026-12-23: «un jetpack que siempre te deja en el mismo lugar»).** Subida de 30 m/s, más lo
  que caías: venir de más alto rebota más. La carrera que traías se conserva entera y gana hasta 6 m/s (tope 24) hacia
  donde pides; dar media vuelta cuesta la mitad. Parado subes recto; corriendo sales largo.
- El arco entero pesa × 1,85, sin quedarse colgado arriba. Mantener Espacio alarga la subida: 12 m con un toque, 16 m
  manteniendo. Corriendo avanzas de 23 a 31 m. No hay apoyo ni equilibrio sobre la moneda.
- En los 0,35 s antes de un aterrizaje que dolería: aterrizaje con moneda (caída a 5 m/s, sin daño 1,5 s).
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
| Rebotar | Q al cerrarse el aro, o mantenida | La caída se vuelve salida hacia donde vas (S-AC-01) |
| Caer con Hierro | E sobre un metal de abajo, y Q al llegar | Más caída, más rebote: E y Q alternadas son la forma experta |
| Picado | C en el aire | Cae × 2,4 |
| Rebote sin metal | Q con el suelo encima y nada que empujar | Gasta una moneda y rebota igual |
| Salto con moneda | Espacio×2 en el aire | Un golpe hacia arriba que conserva tu carrera (S-AC-04); 1 moneda; ruido 10 m |
| Pasar un metal | Soltar E antes de llegar, y Q al dejarlo atrás | Sales lanzado desde él (S-HI-01) |
| Aterrizaje con moneda | Espacio×2 ≤ 0,35 s antes de un golpe que duele | Caída a 5 m/s, sin daño |
| Tapa o placa debajo | Q por intención | Subida silenciosa, sin gastar moneda |
| Trípode | Q mantenida ≥ 0,25 s con metal debajo y 2 alrededor | Subida recta |
| Disparo | Clic izq. (acción) | Moneda (S-AC-10) |
| Rebotar en un guardia | Q cuando tu caída pasa a ≤ 3 m de él | Él al suelo, tú arriba (S-AC-12 R5) |
| Caer sobre un guardia | F en el aire, mirándolo | Sin sentido (S-PE-05); Q al llegar te saca de allí |
Regla: en cualquier tramo aéreo > 1,5 s debe haber al menos un verbo con objetivo válido (P06).

## S-HI-01 — Hierro como tirón recto con llegada (R05, R36)
- El tirón a un ancla va en línea recta hacia el pecho (canon). Su duración depende de la distancia, no de
  una fuerza: `t = clamp(0,35 + d / 45, 0,45, 1,05) s` (0,71 s a 16 m; 1,05 s a 32 m).
- **Suma sobre lo que traes (director 2026-12-25; sustituye al crucero de 30 m/s).** Nunca sale a menos de 20 m/s y nunca pasa
  de 44. El metal tira más cuanto más cerca y cuanto más grande es. Bajar paga; subir y dar media vuelta cuestan. Tirar sin
  más se queda en 22–35 m/s; encadenar el empujón en el momento justo llega a 44.
- **Una pared no te para (director 2026-12-25).** A 8 m/s o más corres por ella: lo que traías contra la pared se vuelve subida
  y lo que traías a lo largo se conserva. Pasas el borde con ello, y Espacio al tocarla te lanza de vuelta. Más despacio,
  te agarras solo si mantienes Espacio (director 2026-12-31); sin él, la pared no te coge.
- Perfil: arranque en 0,1 s; crucero; frenada en los últimos 2 m hasta ≤ 4 m/s, con el ruido de un
  aterrizaje suave (nunca un golpe contra la cornisa).
- **Mantener E te posa; soltarla es pasar (director 2026-12-23).** El tirón a un anclaje te lleva por encima de él, no
  contra él. Si sigues con E, en los últimos 8 m baja al metal y frena. Si la sueltas, pasas sin frenar, y durante
  0,9 s Q empuja ese mismo metal: en el momento justo da el golpe dorado de S-AC-01.
- Bajo un alero, el tirón te desliza hacia fuera hasta librar el borde.
- **Sin péndulo** (retirado el 2026-12-09: el canon tira recto y ningún referente de sigilo usa columpio).
  La fuerza solo actúa a lo largo de la línea: la velocidad lateral que traes no se frena, salvo un 50 %
  en los últimos 3 m para acertar el ancla.
- **Picado de Hierro:** es el Foco de travesía (S-AC-02) sobre un ancla baja y delante; sin regla propia.

## S-HI-02 — Posaderos y colgaderos (P06, R03, R36; aprobado por el director el 2026-12-09)
- **Posadero** (farola con caperuza, alero con remate, reja con travesaño, gárgola; plataforma ≥ 0,8 × 0,8 m):
  la llegada termina agachado y quieto encima (estado «posado»: silueta baja, pasos sin ruido). Se baja
  con Espacio o con otro tirón o empujón.
- **Colgadero** (gancho, viga, barandilla, cadena): la llegada termina colgado de una mano 1,2 m por
  debajo, con pose propia. Colgar no gasta uso (solo encendido). Soltar = caer; Espacio sube si hay un
  borde transitable a ≤ 1,5 m.
- El marcador lleva el icono de la llegada (pie o mano) antes de pulsar.

## S-HI-03 — Elegir el ancla: solo lo que se ve (P04, R36, R38)
- Solo se fija un ancla dentro de la pantalla (margen del 5 % hacia dentro). Si no hay ninguna junto a la mira, la más
  cercana a ella (director 2026-12-23).
- **Nueve de cada diez tejados tienen metal** (chimeneas con sombrerete, remates, polipastos; director 2026-12-23).
- Tres estados del marcador: gris (fuera de alcance o sin visión), color del metal (usable), tachado
  (bloqueado o pesado).
- Si el ancla sale de la pantalla durante el tirón, el tirón sigue y aparece una flecha en el borde.
- Pulsar E sin objetivo válido: sonido seco de rechazo de 0,15 s y destello del marcador gris más cercano.
  Nunca una pulsación muda.
- Las líneas del Hierro son las del Acero (un solo HUD; el grosor dice ancla u objeto).

## S-HI-04 — Atraer objetos a la mano (R34, R35, R37)
- A ≤ 1,5 m de la mano, el objeto deja la física y un controlador lo lleva al punto de mano (0,5 m delante,
  cadera derecha) a ≤ 8 m/s en el último metro; captura con animación sin transición y sonido propio.
- Tope de velocidad por masa: moneda ≤ 25 m/s, arma ≤ 18 m/s, lingote de 6 kg ≤ 14 m/s; tope de duración
  0,8 s (si no llega, se acelera).
- Nunca atraviesa al jugador: con la mano ocupada o con más de 8 kg, se detiene a 1,2 m delante y cae
  (ruido, S-AC-14).
- Trayectoria visible con curva leve de 10–15° hacia la mano; el sonido sale del objeto.
- Lo atraído que golpea a un guardia en el trayecto lo aturde 1 s y hace ruido de impacto.
- Las monedas sueltas se recogen al llegar (recuperar no es una mecánica de sigilo).
- Lo que el mundo presenta como objeto pequeño debe ser un cuerpo rígido; si es estático, es un ancla.

## S-HI-05 — Hierro sobre guardias, por pieza (P11, S-AC-12 R6; desarme aprobado el 2026-12-09)
- Entrada: apuntar (clic derecho mantenido) + E sobre la pieza (E-3, S-AC-09).
- Nunca se arrastra al guardia entero. Detalle por pieza y masa: S-AC-12 R6.
- Tirar de un guardia o de su pieza genera ruido de 6–8 m alrededor de él.

## S-HI-06 — Contrapartida de posarse (P05, R03)
- Un guardia en búsqueda (alerta ≥ 0,5) mira el posadero más cercano a ≤ 15 m cada 8–12 s.
- Un posadero iluminado se ve desde abajo; uno apagado no (S-AC-11).
- El tirón no hace ruido, pero se ve: un guardia que mira el trayecto te ve.
- Trampas en los posaderos: con la progresión.

## S-HI-07 — Gasto y entradas del Hierro
- Encendido en la rueda: 0,2 u/s y muestra la vista. Tirar: 3 u/s más 3 u por pulsación (director 2026-12-25; antes 1 y 0,5).
- **Acero y Hierro se dan la vez (director 2026-12-25).** Usar uno deja a punto el otro 4 s: ese uso es gratis entero, también
  con la barra vacía. Tirar, pasar y empujar casi no gasta; repetir el mismo vacía la barra en unos 740 m de vuelo.
- **Hecho (2026-12-10), igual para el Acero** (empujar con Q, Espacio×2 y empujar abajo): sin metal, Q/E y la
  moneda bajo los pies no hacen nada, salvo que su pareja lo haya dejado a punto. Barra llena (100 u): ~30 s de empuje continuo o ~8 min solo encendido.
  El frasco «Acero y Hierro» llena los dos. `metal_reserves.gd` (`charge_use`, `can_use`).
- E = travesía (elección asistida, S-AC-02). Clic derecho mantenido + E = acción sobre la pieza apuntada.
  El clic derecho deja de ser `iron_pull`.

## S-AC-07 — Combate con Acero (P11)
**Manda `12_COMBATE.md` (S-CO, 2026-12-23)** en lo que difiera de esta sección, de S-AC-09, S-AC-10, S-AC-12 y de S-HI-04.
Monedas con daño por zona (S-AC-10) y empujones a piezas según masa y sorpresa (S-AC-12). Abrir la guardia
de un escudo y atraer piezas de enemigos es del Hierro de acción (apuntar + E, S-HI-05). El metal que atraviesa un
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
- Vida del guardia humano 100; daño 40 (≤ 15 m) → 30 (35 m). La cabeza mata siempre, con casco o sin él
  (director, 2026-12-23; ruido del cuerpo 6 m). Torso sin coraza ×1
  (trastabilla 0,6 s y grita). Coraza o escudo ×0 (rebota; la coraza hace trastabillar 0,3 s). Brazo ×0,5
  (mano armada: suelta el arma). Pierna ×0,75: la rodilla, o la segunda moneda en las piernas, lo tumba 2,7 s (con Peltre, la tercera) y desde la segunda cojea a 1,15 m/s.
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
- La luz que se pinta en el suelo es la misma que usa la regla de visibilidad (`15_SIGILO.md`).
- Sin luces dinámicas nuevas: siguen siendo las 8 que siguen a las lámparas cercanas.

## S-AC-12 — Masa, piezas y tipos de enemigo
- Protagonista 60 kg. Masa de juego: Vigía 55, Soldado de la Guarnición 90, Guardia pesado 120, Matón de
  Peltre 95, Matanieblas 70 (sin metal), Obligador 65 (sin metal); Inquisidor: jefe, clavos no empujables.
- R1: una pieza puesta o sujeta pesa lo que el guardia; si está desprevenido (alerta < 0,5 y sin verte en 3 s)
  casco, arma de mano y farol cuentan solos. Coraza y escudo, siempre con el guardia.
- R2: más ligero que 60 kg → golpe de 10 m/s × alcance (derribo ≥ 5 m/s, sin arrastre al mantener); igual o
  más pesado → nada, avisado antes con «PESADO» tachado.
- R3 (rehecha el 2026-12-23): fuera de una pelea, empujar a un guardia no te mueve. **En pelea, Q empuja la coraza del que
  tienes pegado (≤ 2,5 m):** él sale despedido a 9 m/s y tú hacia donde pulses. Si allí hay otro guardia (≤ 11 m), saltas
  sobre él y le pegas al llegar; sin tecla de dirección, solo se mueve él. Quien choca con una pared a ≥ 3,5 m/s cae sin
  sentido.
- R4: guardia ligero a ≤ 1,5 m de un borde con caída > 4 m se cae (> 8 m: muere).
- R5 (rehecha el 2026-12-23, solo contra la familia con mucho metal): **un guardia debajo de ti es un farol que se cae.**
  Vale cuando tu caída pasa a ≤ 3 m de él y está a ≤ 14 m; no hace falta apuntar. Con el golpe justo queda sin sentido; si
  empujas antes, cae 2,5 s y grita. Tú rebotas con las reglas de S-AC-01. Al Bruto le protege el Peltre una vez.
- Tabla completa por tipo y pieza: `docs/INVESTIGACION/01_ACERO.md`, §4.
- **Aprobado por el director (2026-12-09, canon):** tres familias por metal. Con mucho metal (guardia
  de puerta, de casa noble, Inquisidor): casco, coraza, arma, hebilla y bolsa. Con poco metal (alomántico
  de una casa, skaa armado): solo la bolsa de monedas a la cintura o la espada. Sin metal (cazanieblas,
  obligador): ninguna diana, e invisibles a la vista del Acero. Los clavos nunca son diana. Aplastar, solo
  sobre la familia con mucho metal. Ver `01_ACERO.md`, anexo C.
- R6 (Hierro, 2026-12-09, `02_HIERRO.md` §6): arma de mano, casco o bolsa de un guardia desprevenido salen
  solos y llegan a tu mano (S-HI-04); el guardia queda desarmado y en sospecha, sin aturdir. Alerta: la pieza
  pesa lo que el guardia. Igual o más pesado que 60 kg → nada («PESADO» tachado); tú tampoco te mueves
  (director, 2026-12-09: se descarta la carga canónica hacia él). Más ligero → tambaleo de 0,8–1,2 m hacia ti y 1,0 s
  sin actuar, nunca arrastre al mantener; cae 2,5 s solo si choca o pierde el apoyo (R4); distancia final
  ≥ 2,5 m. El metal dentro del cuerpo nunca es diana.
- Desbloqueable: «Empujón firme» (piezas solas aunque esté alerta).
- R7 (2026-12-23): la moneda que te dispara un Lanzamonedas se devuelve empujando mientras la miras. Volar no la
  devuelve sola.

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
| S-AC-04 | Hecho con Espacio×2. 2026-12-10: altura según cuánto se mantiene (≈ 14 m a ≈ 44 m); en el aire el rumbo del empuje gira hacia la cámara (≤ 35°, sin perder altura); alcance 50 m. Las dos monedas (salto y apuntada) se quedan en el mundo y se recogen pisándolas. |
| S-AC-05 | Hecho (2026-12-10): 100 monedas; toda moneda disparada se queda en el mundo; como mucho 64 sueltas (la más vieja vuelve a la bolsa). |
| S-AC-06 | Freno de capa **retirado** (director, 2026-12-08: la capa de bruma es solo visual). Agacharse va en C. Empujón lateral y picado de Hierro ya los cubren la intención y la física. |
| S-AC-07 | Parcial: empujar la armadura derriba (guardia de 70 kg, una sola pieza). Pendiente: S-AC-10 y S-AC-12. |
| S-AC-08 | Hecho: pausa de impacto, temblor, clang por masa y zumbido mientras actúa. La capa procedural se **eliminó** (director, 2026-12-09). Pase de demo (2026-12-10): empujarse suena (soplido), sacude la cámara y abre el FOV hasta 3°; matar o aplastar a un guardia da 0,3 s de cámara lenta (mundo ×0,25, jugador ×0,4). |
| S-AC-09 a S-AC-13 | Parcial (2026-12-10). Hecho: S-AC-10 apuntado sobre el esqueleto animado (2026-12-10, director: «sistema de apuntado avanzado»; referentes en `research_notes/Enemigos canónicos/danio_referentes.md`): 21 cápsulas por hueso (cabeza, cuello, hombros, pecho, vientre, cadera y, por lado, brazo, antebrazo, mano, muslo, espinilla y pie), el rayo toma la primera; entre las piernas o junto al cuerpo es fallo (sin daño, el guardia lo oye pasar y busca). La moneda va al punto exacto del hueso bajo la retícula. Daño 40 (≤ 15 m) → 30 (35 m), ±5 % salvo lo letal. Cabeza y cuello matan sin azar (el cuello en silencio; con casco la primera moneda lo hace saltar, salvo de frente a la cara). Pecho y vientre: coraza rebota (×0, 0,3 s); sin coraza pecho ×1, vientre ×1,25, cadera ×1. Brazo o antebrazo derecho ×0,5 y mano derecha ×0,35 desarman; el izquierdo solo hiere ×0,5. Muslo ×0,75 tambalea 1 s; rodilla (≤ 0,12 m de la articulación) ×0,6 y cae 1,5 s; espinilla y pie ×0,5, cojea. Acumulado: dos heridas en las piernas y no persigue; desarmado y con vida ≤ 40 se rinde (no pelea, sigue gritando al recibir). Escudo del matabrumas: para todo lo que llega de frente salvo cabeza y cuello. Etiqueta al apuntar con el resultado y color: letal rojo, desarma/cae/cojea/casco ámbar, rebota/para/fallo tenue; S-AC-11 lámparas (moneda apuntada rompe el cristal, ruido 15 m; el primer guardia la vuelve a encender en 6 s al 60 %; Q nunca la rompe); S-AC-12 tipos canónicos (investigación 2026-12-10, `research_notes/Enemigos canónicos/`): soldado (casco, coraza, porra; única familia con metal; 90 kg), matabrumas (sin metal, escudo de madera que para monedas de frente; 75 kg), Ojo de Estaño (sin metal, oído ×2; 65 kg), Bruto de Peltre (sin metal, pesado: 120 kg, vida 250, cuerpo ×0,25, dos monedas a la cabeza en ≤ 10 s, la rodilla lo tumba 0,8 s; golpe 35); el distrito: 5 / 1 / 1 / 1; S-AC-12 R5 Aplastar (solo soldados). R2 «PESADO» hecho (director 2026-12-10: «simplemente no pasará nada»; más adelante el personaje dirá que es demasiado pesado): al guardia con masa ≥ la tuya (75 kg en el juego; el soldado pesa 90) ni Acero ni Hierro lo mueven ni te mueven; el marcador lleva una cruz tenue; el Hierro solo le arranca el arma y Aplastar sigue funcionando desde el aire. S-AC-13 hecho (2026-12-10): 780 tapas, celda de 34 m con hasta 6 intentos, a >= 10 m de las farolas, fuera del canal, de la muralla y de los terrenos de las fortalezas; una tapa a <= 30 m en el 96 % de la calle muestreada (objetivo 95 %). Empujarse desde cualquier ancla se oye a 4 m (solo el impulso). Rendido: se arrodilla; dos heridas en las piernas: persigue andando. Sangre (director 2026-12-10): el guardia herido por una moneda deja una gota al recibirla y otra cada 1,5 m (máx. 128 en el mundo, una sola llamada de dibujo); otro guardia que patrulla o busca y ve una gota ajena a ≤ 6 m con luz ≥ 0,35 (farola o su propio farol) sospecha y va a la gota más reciente de ese rastro. Duran la noche; al morir tú se borran. |
| S-AC-14 | Hecho (2026-12-10): anillo de ruido al apuntar (radio real, ámbar si hay un guardia dentro), expansión 0,4 s al chocar, lanzamiento visto atribuido al jugador, el guardia que investiga recoge la moneda, una moneda sola ya atrae (conciencia ≥ 0,4). |
| S-HI-07 | Hecho el gasto (2026-12-10); las entradas, con E-3. |
| S-HI-01 a S-HI-06 | Hecho (2026-12-10): tirón con crucero ≤ 30 m/s que amortigua la velocidad lateral y frena al llegar; posadero (llegas agachado encima, 0,3 m) y colgadero (quieto a 1,2 m, sin gastar); E sin objetivo suena a rechazo; lo atraído llega a la mano con tope por masa (25/18/14 m/s) y nunca te atraviesa; Hierro sobre un guardia lo desarma (la porra desaparece, sospecha, ruido 7 m), sin arrastre; el guardia que busca mira a la farola más cercana (≤ 15 m) cada 8–12 s. Marcador con pie (posadero) o mano (colgadero) antes de pulsar E; Espacio colgado sube al borde si lo hay y, si no, salta 7,5 m/s hacia arriba y suelta. |
Detalle: `docs/PASS_23_BIBLIA_ACERO_HIERRO.md`. Interruptor: `Player.bible_controls`.
