# Convertir el Estaño en oído, no en rayos X

El Estaño de hoy es el modo detective que Rocksteady tuvo que rebajar. Al encenderlo, la bruma desaparece del todo (densidad ×0,07) y todas las personas a 110 m o menos se ven en azul, también a través de paredes, aunque estén quietas y calladas. Un frasco lo mantiene así unos 4 minutos. El riesgo que promete la biblia está apagado:
- **Luz.** El deslumbramiento solo existe al avivar, y avivar está prohibido.
- **Ruido.** Solo aturde si un guardia da la alarma a 10 m o menos, cuando ya te han descubierto.

Con las siluetas a la vista, escuchar no aporta nada. A más de 40 m, además, la silueta es un punto azul de pocos píxeles. Y con 3–5 personas reveladas se suman 31–42 llamadas de dibujo.

La propuesta toma al pie de la letra la decisión del director, «siluetas como The Last of Us Part II». Ahí, ver a través de paredes **es escuchar**, y solo muestra a quien hace ruido.

**Estaño encendido** (pasivo):
- Aclara la bruma y la noche como hoy.
- Afina el oído.
- Muestra un **contorno solo de lo que tienes a la vista**, hasta 60 m.
- Dibuja el **anillo de tu propio ruido**, como Mark of the Ninja.

**Escuchar** (mantener Ctrl en el suelo con Estaño):
- Muestra a través de paredes a quien hace ruido a 25 m o menos, con un máximo de 4.
- Te ralentiza.
- Gasta más.
- Te deja más expuesto a los ruidos fuertes, que es el arma canónica contra un Tineye: los palos de ruido de un Ahumador contra Vin.

**Ctrl** deja de tener dos dueños con una regla física: **en el suelo escucha; en el aire es el Foco de travesía**.

Sin avivar, el riesgo de la luz pasa a ser un deslumbramiento suave que no quita el control.

Coste estimado en la HD 620: igual o menor que hoy, porque se dibujan menos siluetas y solo mientras se escucha. Nada de esto se ha jugado ni se ha medido en el equipo objetivo.

> **Precedencia.** Manda `docs/INVESTIGACION/00_DECISIONES.md`; después `01_ACERO.md` y `02_HIERRO.md`; después, la biblia. Las medidas se tomaron con una sonda en la ciudad real (`scenes/luthadel.tscn`, con guardias), en Godot 4.7.2 con el renderer Compatibility bajo Xvfb, en la rama `ccr-d9e3ccd1-sc3zzc` (commit 668ef9a). El detalle y las capturas están en `research_notes/Estaño frente a juegos de éxito/juego_actual_estano.md` y `estano_hoy_capturas.png`. Los números propuestos son **iniciales**: se ajustan al jugar.

## El Estaño actual lo enseña todo y no cuesta nada

Código: `scripts/metals/tin_controller.gd`, `scripts/perception/tin_silhouette.gdshader`, `scripts/perception/listening_controller.gd` y `scripts/perception/sound_bus.gd`.

| Tema | Hoy (medido) | Brecha principal | Propuesta | Prioridad | Coste HD 620 (estimado) |
|---|---|---|---|---|---|
| Siluetas | Todas las personas a ≤ 110 m, con relleno sólido a través de paredes; a > 40 m son un punto | Se ve a quien está quieto y callado tras un muro: radar | Pasivo: contorno solo a la vista, ≤ 60 m. Escuchando: a través de paredes solo quien hace ruido, ≤ 25 m, máximo 4 | A | Menor que hoy |
| Escuchar | F mantenida; movimiento al 45 %; huellas de sonido con error; queda redundante | Está separado del Estaño; Ctrl tiene dos dueños | Ctrl en el suelo con Estaño = escuchar; en el aire = Foco | A | 0 |
| Riesgo | Luz: nunca (solo al avivar). Ruido: alarma a ≤ 10,5 m, 1 s | Sin desventaja durante el sigilo | Escuchando, ruido fuerte a ≤ 20 m aturde 2 s; luz fuerte cercana deslumbra 0,8 s sin quitar el control; enemigos con ruido (C) | A/B | ≈ 0 |
| Bruma y noche | Bruma ×0,07; exposición ×1,6 | La estética del juego desaparece mientras arde | Decisión del director: ×0,07 en la base. Se pregunta si invertir (decisión 1) | — | 0 |
| Información de sistema | Nada sobre tu propio ruido | El sigilo depende de saber cuánto ruido haces | Anillo de tu ruido con Estaño encendido | B | ≤ 0,02 ms |
| Gasto | 0,4 u/s (unos 4 min por frasco) | Escuchar no gasta nada aparte | Pasivo 0,4 u/s; escuchar +0,6 u/s | A | 0 |
| Detección por otros | Nadie nota que quemas Estaño | El Bronce lo detecta en el canon | Con la progresión: enemigos con Bronce | C | — |

## Seis frentes del Estaño

Cada frente sigue el mismo orden: **Hoy · Canon y referentes · Brecha · Propuesta · Prioridad y coste**.
- **Prioridad:** A = antes de cualquier contenido nuevo; B = siguiente pase; C = con la progresión.
- **Coste:** es siempre una estimación sin medir para el i3-7100U + HD 620, a unos 720p y 60 FPS (presupuesto de 16,7 ms).
- **Fuentes:** `research_notes/Estaño frente a juegos de éxito/`, en tres notas: `estano_canon.md`, `estano_referentes.md` y `estano_verificacion.md` (la ronda de comprobación contra las páginas completas).

### 1. Siluetas: ver lo que tienes delante, oír lo que hay detrás

**Hoy.**
- Todas las personas del grupo `tin_detectable` a ≤ 110 m reciben un `material_overlay` con `depth_test_disabled`. Detrás de una pared tienen relleno sólido #008CFF; a la vista, contorno y un 18 % de tinte.
- En la ciudad: 3–5 personas reveladas desde la plaza, los tejados skaa, el bulevar o el canal, sin que nadie haga ruido.
- Con la cámara de juego (60° de FOV vertical a 720p), una persona de 1,8 m mide unos `1122 / d` píxeles: 28 px a 40 m, 19 px a 60 m y 10 px a 110 m. En las capturas, a esas distancias son un punto azul.

**Canon y referentes.**
- **Canon:** ninguna de las fuentes leídas describe ver personas a través de un muro con Estaño. Lo verificado:
  - Aclara la bruma, que sigue ahí: «the mists less thick... Yet, they were still there» (El Pozo de la Ascensión, cap. 1).
  - Da ventaja de vista frente a los que no son alománticos.
  - Sin Estaño, «the mists distorted sounds»; con Estaño, Kelsier oye con «supernatural ears» y puede «judge the direction accurately» (El Imperio Final, Prólogo).
- **TLOU2 y Part I:** el modo escucha es un modo que se mantiene pulsado y muestra a quien hace ruido. La escucha mejorada de accesibilidad barre de 10 a 30 m en 1–5 s, con un tono según la altura (PlayStation). En la dificultad Grounded el modo escucha se quita, y existe el modificador «Infinite Listen Mode Range» (Naughty Dog). Que haya un modificador para quitar el límite confirma que, por defecto, lo hay.
- **AC Odyssey:** su Revelación llega a 30 m (Ubisoft).
- **Arkham:** Rocksteady admitió que el modo detective era demasiado fuerte: «we're going to try not to do that mistake again», y quiso hacerlo «more like augmented reality next time» (Game Informer, 2010).
- **Hitman 2 (2018):** una guía dice del Instinto gratuito que «makes the game much easier» (y a la vez recomienda usarlo siempre).
- **Ghost of Tsushima:** la escucha enfocada ralentiza y muestra siluetas a través de estructuras, y Ghost of Yōtei la quita (sin verificar: la fuente dio 403 en la verificación).

**Brecha.** 110 m a través de paredes no tiene base en el canon y supera con mucho cualquier alcance publicado. Además, convierte escuchar en un adorno: si ya ves a todos, no necesitas oírlos.

**Propuesta.**
- **Estaño encendido, sin escuchar.**
  - Contorno con un tinte del 18 % **solo con línea de visión**, hasta **60 m** (unos 19 px de alto a 720p).
  - Sin relleno a través de paredes.
  - El contorno sirve para leer a una persona dentro de la bruma, que es lo que el canon da.
- **Escuchando.**
  - A través de paredes solo aparece **quien ha hecho ruido** en los últimos 2,5 s y está a ≤ 25 m.
  - Opción de accesibilidad: 10–30 m, como en TLOU.
  - **Máximo 4** a la vez: los más cercanos o los más ruidosos.
  - Quien está quieto y en silencio sigue invisible tras un muro, como hoy en las huellas de sonido.
- **Persistencia.** Al soltar, las siluetas escuchadas quedan 4 s como eco que se apaga (Black Flag y Unity: lo marcado persiste).
- **Color.** El azul #008CFF es también el de las líneas de Acero y Hierro (S-AC-02), y en la bruma nocturna se confunde con el cielo. Se propone un blanco cálido (#F2E6C8) para las personas y dejar el azul solo para el metal. Lo decide el director (decisión 2).
- **Dificultad alta** (C): quita las siluetas a través de paredes y deja las huellas de sonido (TLOU2 Grounded).

**Prioridad y coste.** A. Coste menor que hoy:
- Hoy son +31–42 llamadas de dibujo con 3–5 personas, todas a la vez.
- Con la propuesta, el contorno solo dibuja a quien está a la vista (que ya se dibuja), y el relleno a través de paredes, como mucho 4 personas y solo al escuchar.
- Meta a medir: ≤ +20 llamadas con 4 siluetas.
- El sombreador sigue leyendo la textura de profundidad. Su coste en la HD 620 está sin medir y es la primera medida que hay que hacer en el equipo real.

### 2. Escuchar es del Estaño, y Ctrl se reparte por suelo y aire

**Hoy.**
- Escuchar es F mantenida: movimiento al 45 %, sin correr, huellas de sonido en la posición estimada por el bus (con un error que crece con la distancia y los muros) que duran 2,5 s.
- Hay una escucha mejorada de accesibilidad (barrido de 1–5 s, 10–30 m).
- El oído del Estaño (×2,4) se multiplica por el de escuchar (×1,6). Los pasos de un guardia que camina (7 m) se oyen a 16,8 m con Estaño y a 26,9 m escuchando.

**Decisión del director y choque.**
- El director quiere que escuchar sea «Ctrl mantenido con el Estaño ardiendo», como el Foco con Acero o Hierro, y que F deje de escuchar.
- Desde la ronda de la rueda pueden arder todos los metales a la vez. Con Acero y Estaño encendidos, Ctrl tiene dos dueños.
- La investigación de referentes propone una tecla del Estaño con «pulsar = encender, mantener = escuchar». No sirve aquí: el director quitó las teclas de encender y apagar (todo va en la rueda).

**Canon y referentes.**
- **Canon (anotación de El Héroe de las Eras, cap. 26):** el Estaño ayuda a aislar «solitary conversations» en una sala llena y deja que la mente «filter out the mist». Sale de quemar Estaño de forma normal, no de avivarlo: concentrarse en oír es canon y no es avivar.
- **Ghost of Tsushima:** la escucha enfocada ralentiza (sin verificar).
- **Syndicate, Mirage y Black Flag:** la visión se apaga al correr o pelear.

**Propuesta.**
- **Regla de Ctrl.** Con el Estaño ardiendo, **Ctrl en el suelo = escuchar; Ctrl en el aire = Foco de travesía**. Sin Estaño, Ctrl en el suelo no hace nada, como hoy el Foco sin metal elegido.
  - La regla es física y se ve: el Foco existe para redirigir una trayectoria en el aire (Ronda tarde), y escuchar es quedarse quieto.
  - Si escuchas y saltas, la escucha se corta y Ctrl pasa a ser el Foco en cuanto dejas el suelo. Si aterrizas con Ctrl mantenido, el Foco se corta y no empieza a escuchar hasta volver a pulsar.
- **Coste en movimiento.** Movimiento ×0,45 (como hoy), sin correr. Se corta al atacar, al recibir daño o al ser descubierto.
- **Gasto.** Escuchar suma 0,6 u/s a los 0,4 u/s del Estaño encendido: 1,0 u/s en total, unos 100 s de escucha continua por frasco. No se muestra ningún temporizador: Rocksteady probó uno en el modo detective y lo descartó (R17; la cita de Kotaku, «felt bad and very un-Batman», no se pudo releer en la verificación: 403).
- **F queda libre** para `05_CONTROLES.md`.
- **Accesibilidad:** escuchar en modo alternar. Se mantiene la escucha mejorada.

**Prioridad y coste.** A. Cero: es el mismo controlador con otra entrada.

### 3. Riesgo sin avivar: el ruido es el arma contra un Tineye

**Hoy.**
- **Luz:** el aturdimiento por deslumbramiento (`light_stun_glare` 0,75, 1,6 s) solo ocurre en el nivel 2 (avivar), que `set_flare` rechaza. Nunca ocurre.
- **Ruido:** aturde 1,0 s si un sonido tiene sonoridad ≥ 35 y está a ≤ sonoridad × 0,25 × oclusión. Solo la alarma de guardia (42) o la caída de otro desde gran altura (hasta 40) lo cumplen, a unos 10 m.

**Canon y referentes.**
- **Canon verificado (El Pozo de la Ascensión, cap. 2):** un Ahumador lleva **palos de ruido** a propósito contra Vin: «her tin-enhanced ears overreacting to the sudden sound», «Pain shot through her head».
- Avivar amplifica también el dolor. Quemar de forma normal no tiene coste a largo plazo: Vin lo quema siempre de noche. El daño de Spook viene de avivar («serious damage to his body by ignoring the advice not to flare», anotación de El Héroe de las Eras, cap. 14).
- En la misma escena, el Ahumador que oculta al grupo es el que lleva los palos de ruido. Al final lo mata el Vigilante desde un tejado, y Vin usa después los palos como porra.
- Los destellos que ciegan a un Tineye no tienen cita directa. Lo más cercano: con Estaño, Kelsier ve «the dull firepit flaring to near-blinding brightness» (El Imperio Final, Prólogo). Apoya un deslumbramiento suave, no un aturdimiento.
- **Splinter Cell:** las gafas ciegan con luz fuerte (sin verificar).
- **Rainbow Six Siege:** ofrece opciones para suavizar destellos y pitidos (verificado).
- **Rocksteady:** el riesgo debe estar en el mundo, no en un temporizador (R17).

**Brecha.** El Estaño no tiene ninguna desventaja mientras te escondes. La biblia (S-ES-03, S-ES-04) se apoya en avivar, que está prohibido.

**Propuesta.**
- **Ruido, quemando.** Se mantiene: sonoridad ≥ 35 a ≤ sonoridad × 0,25, 1 s de aturdimiento.
- **Ruido, escuchando** (el oído concentrado): sonoridad ≥ 25 a ≤ sonoridad × 0,5, 2 s de aturdimiento.
  - Entran la caja rota (30 → 15 m), la alarma (42 → 21 m) y un aterrizaje fuerte ajeno.
  - El jugador decide: escuchar cerca de una zona ruidosa es arriesgarse.
- **Luz, sin avivar.** Con el Estaño encendido, una luz fuerte **nueva** a ≤ 8 m que entra en la pantalla (el farol de un guardia que se gira hacia ti, una puerta que se abre a un interior iluminado, un relámpago) da un **deslumbramiento suave**:
  - la exposición sube a ×3 y vuelve a ×1,6 en 0,8 s;
  - el control se mantiene y no hay aturdimiento.
  - Es un aviso con coste (pierdes la lectura de la escena un momento), no un castigo.
- **Durante el aturdimiento,** como hoy: no hay siluetas y el oído baja a ×0,2.
- **Enemigos (C):** un guardia con campana o palos de ruido, sobre todo en casas nobles con alománticos, que los usa al sospechar. Es el enemigo canónico del Ahumador.
- **Accesibilidad:** suavizar el destello (destello oscuro, como en Siege), bajar el pitido y una opción para quitar el aturdimiento.

**Prioridad y coste.** A (ruido escuchando) y B (luz sin avivar, enemigos). Coste ≈ 0: las mismas comprobaciones de hoy con otros umbrales. Las luces cercanas ya se consultan en `_compute_glare`.

### 4. Bruma y noche: la decisión del director frente al canon

**Hoy.**
- Densidad de la bruma ×0,07 y exposición ×1,6.
- En las capturas, la plaza pasa de una bruma gris densa a una noche limpia con las ventanas encendidas.
- El director decidió estos valores como base, y los anteriores (×0,35, 75 m, ×1,6) como ajuste de accesibilidad.

**Canon.** La bruma se aclara pero sigue ahí («Yet, they were still there»).

**Brecha.** La bruma es el pilar visual del juego. Con el Estaño encendido desaparece, y como el Estaño se lleva encendido casi siempre (Vin lo quema siempre de noche, canon), el jugador verá el juego sin bruma casi todo el tiempo.

**Propuesta.** No se cambia sin el director (decisión 1). Hay dos caminos:
- **Mantener ×0,07** (su decisión). Las siluetas en contorno de 60 m siguen leyéndose.
- **Invertir:** ×0,35 en la base (canon: la bruma sigue ahí) y ×0,07 como opción de accesibilidad o de comodidad.
  - En los dos casos, el contorno de 60 m es lo que permite leer a las personas.
  - Si se invierte, conviene medir en el equipo real si a 60 m el contorno se ve a través de una bruma ×0,35.

**Prioridad y coste.** Decisión. Coste cero.

### 5. Información de sistema: tu propio ruido

**Hoy.** El jugador no ve cuánto ruido hace. S-AC-14 dibuja el anillo de la moneda; los pasos, los aterrizajes y la caja rota no tienen anillo.

**Referentes.** Mark of the Ninja dibuja con un anillo hasta dónde llega cualquier ruido que un enemigo pueda oír, y su diseñador cuenta que el juego solo se entendió cuando el efecto coincidió con el radio (R32). Que la Visión Oscura de Dishonored 2 dibuje conos de visión está sin verificar.

**Propuesta.**
- Con el Estaño encendido, cada ruido del jugador (pasos, aterrizaje, golpe) dibuja un anillo en el suelo con su **radio real** para un oído medio. Es el mismo modelo que el bus de sonido.
- Los ruidos ajenos fuertes (≥ 25) dibujan su anillo si los oyes.
- El Estaño pasa de enseñar *quién hay* a enseñar *qué oye cada uno*, que es lo que sirve para el sigilo.

**Prioridad y coste.** B. ≤ 0,02 ms: una malla de anillo reutilizada, con como mucho 6 a la vez.

### 6. Detección por otros alománticos

**Canon (El Pozo de la Ascensión, cap. 1):** el Bronce detecta a quien quema Estaño, salvo que haya Cobre. No hay ninguna señal física visible.

**Propuesta (C, con la progresión):** los enemigos con Bronce (Inquisidores, algunos guardias de casa noble) notan que quemas Estaño a ≤ 30 m y pasan a sospecha. Da un motivo para apagarlo y conecta con el Cobre. No se toca hasta que existan esos enemigos.

## Dos decisiones delegadas: la regla de Ctrl y el máximo de 4

**Ctrl por suelo y aire (decisión).** Se compararon tres opciones:
- **Ctrl = escuchar solo si no hay objetivo de Acero o Hierro bajo la mira.** Es frágil: el jugador no sabe qué hará Ctrl.
- **Una tecla propia del Estaño con pulsar o mantener.** Contradice la decisión de quitar las teclas de encender y apagar.
- **Suelo frente a aire.** Se lee sin HUD, sale del uso real de cada modo (el Foco redirige trayectorias en el aire; escuchar pide estar quieto) y no añade teclas.

Se elige suelo frente a aire. Si la prueba muestra que el jugador quiere el Foco de travesía en el suelo (por ejemplo, para preparar un salto con Acero), la alternativa es dejar escuchar en F, que hoy funciona. Lo decidirá `05_CONTROLES.md`.

**Máximo de 4 siluetas a través de paredes (decisión).** Black Flag limita las marcas a 10, y TLOU limita el alcance. Un límite de 4 deja la información útil (los que tienes encima), limita el coste de dibujo en la HD 620 y evita volver al radar.

## Decisiones para el director

> **Respondidas el 2026-12-09:** 1 deslizador «Bruma con Estaño» de 0 a 1 que elige el jugador (por defecto 0,07); 2 blanco cálido; 3 sí; 4 suelo = escuchar, aire = Foco. Métricas: las tres aceptadas (Q-B12 a Q-B14 de la biblia).

1. **Bruma con Estaño:** ¿se mantiene ×0,07 en la base (tu decisión) o se invierte (×0,35 en la base, canon; ×0,07 como opción)?
2. **Color de las personas:** ¿blanco cálido para las personas y el azul solo para el metal, o se mantiene el azul #008CFF?
3. **Siluetas:** ¿se aprueba el reparto: a la vista con Estaño (≤ 60 m) y a través de paredes solo al escuchar (≤ 25 m, quien hace ruido, máximo 4)?
4. **Ctrl:** ¿suelo = escuchar, aire = Foco?
5. **Métricas:** ¿cuáles de las tres candidatas (abajo) se aceptan?

## Cambios a la biblia, código a código

«CAMBIAR» sustituye el código entero; «NUEVO» lo crea.

### 06_PELTRE_ESTANO.md

**CAMBIAR** S-ES-01 a S-ES-04 y **NUEVO** S-ES-05 y S-ES-06:
```markdown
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
```

**CAMBIAR** en la tabla de estado la fila «S-ES-01 / S-ES-02 | Ya cubiertos…» por «S-ES-01 a S-ES-06 | Pendiente (revisados el 2026-12-09, `03_ESTANO.md`)…», y **BORRAR** la fila S-ES-04.

### 03_REFERENCIAS.md

**CAMBIAR** el título «(R01–R39)» por «(R01–R40)».

**AMPLIAR** R17, R24 y R25, y **NUEVO** R40 al final de la sección D:
```markdown
Hego (Game Informer, 2010): «[We'll] make it more like augmented reality next time». → S-ES-01, S-ES-02.

Rainbow Six Siege: opciones de accesibilidad para suavizar destellos (destello oscuro) y el pitido. → S-ES-03.
[Ubisoft](https://news.ubisoft.com/en-us/article/r2MFilRathMnz0nZ3zosN/rainbow-six-siege-accessibility-spotlight)

Escucha mejorada de accesibilidad: barrido de 10–30 m en 1–5 s, tono según la altura, mantener o alternar
(PlayStation). Grounded desactiva el modo escucha; modificador «Infinite Listen Mode Range» (Naughty Dog). → S-ES-02.
[PlayStation](https://www.playstation.com/en-us/games/the-last-of-us-part-ii/accessibility/) ·
[Naughty Dog](https://www.naughtydog.com/blog/the_last_of_us_part_ii_grounded_update)

**R40 — Assassin's Creed: Visión de Águila (Ubisoft).** Unity: unos 8 s de efecto y 5 s de recarga; Black Flag:
hasta 10 marcas que persisten; Syndicate y Mirage la apagan al correr o pelear; Odyssey (Revelación): 30 m.
→ S-ES-02 (se corta al correr; lo marcado persiste; alcance corto).
[Ubisoft](https://news.ubisoft.com/en-us/article/QY8tzBhcLR3IxPf59F5rr/the-evolution-of-assassins-creeds-eagle-vision)
```

### 00_INDICE.md

**CAMBIAR** «R01–R39» por «R01–R40».

### 09_CHECKLIST.md

**NUEVO** Q-A08 al final de la prioridad A y Q-B11 al final de la prioridad B:
```markdown
- **Q-A08** Con Estaño y sin escuchar, nadie se ve a través de una pared; escuchando, como mucho 4 y solo quien hizo
  ruido en los últimos 2,5 s (S-ES-01, S-ES-02).
- **Q-B11** Ctrl con Estaño escucha en el suelo y es el Foco en el aire; ningún Ctrl se suelta en < 0,3 s para repetirlo
  porque hizo lo que no se quería (S-ES-02).
```

## Tres métricas candidatas además de la fija

**La fija: menos de 1 objetivo no deseado por minuto.** El Estaño no elige objetivos y no cuenta. La regla de Ctrl sí: un Foco que se activa cuando el jugador quería escuchar, o al revés, cuenta como no deseado. Se mide con el registro por pulsación: Ctrl soltado en < 0,3 s y vuelto a pulsar.

**Candidata 1 — Escucha dosificada: entre el 10 % y el 30 % del tiempo de sigilo.** Es la parte del tiempo en zona vigilada que se pasa escuchando. Por debajo del 10 %, escuchar no sirve; por encima del 30 %, el juego se juega desde el modo, que es la lección de Arkham. Se mide en partidas grabadas.

**Candidata 2 — Guardias localizados antes de verte ≥ 70 %.** Es el porcentaje de guardias que el jugador ha tenido en contorno o en escucha antes del primer momento en que ese guardia lo ve. Mide si el Estaño cumple su función de planear sin ser un radar. Se mide en partidas grabadas, con el registro de percepción de la IA.

**Candidata 3 — Silueta legible: ≥ 16 px de alto al alcance máximo a 720p.** Con 60 m son unos 19 px; hoy, a 110 m, unos 10 px. Se comprueba con una captura en el equipo real.

## Lo que sigue sin verificar y sin probar

**Nada de este informe lo ha jugado una persona.** Las medidas de dibujo son con renderizado por software: valen los recuentos, no los tiempos. No se ha medido la lectura de profundidad del sombreador en la HD 620. La regla de Ctrl, los umbrales de aturdimiento y el deslumbramiento suave no se han probado. No se sabe cuánto tiempo escucha un jugador.

**Canon sin verificar** (detalle en `estano_canon.md`):
- Que el Estaño no vea en la oscuridad total.
- Los destellos que ciegan a un Tineye y la advertencia de Kelsier.
- Oír a través de paredes con cita.
- La venda y la lana de Spook.
- Que todos los Mistborn lo quemen siempre de noche (solo está verificado para Vin).
- Las WoB del Arcanum: wob.17thshard.com no resuelve en esta sesión; coppermind.net y 17thshard.com dieron 403.

**Referentes sin verificar:**
- La cita de Kotaku sobre el temporizador del modo detective y la página de Ghost of Tsushima y Yōtei (403 en la verificación).
- Que la escucha de The Witcher 3 amplíe su alcance con mejoras (no aparece en la página leída).
- Los inhibidores y escáneres de Arkham Knight.
- La barra del Instinto en Hitman Absolution.
- La ceguera de las gafas en Splinter Cell.
- Los conos y el coste de la Visión Oscura de Dishonored 2.

Ningún referente publica el alcance base del modo escucha, de la Visión de Águila, del Instinto ni de la escucha enfocada.

**Webs que rechazaron el acceso automático** (no se intentaron esquivar): coppermind.net, wob.coppermind.net, fandom.com, 17thshard.com, Reactor (ensayo de 2012), twinfinite.net, destructoid.com y primagames.com. blog.hyperx.com no resuelve; callofduty.com no respondió.

## Conclusión

El Estaño tiene un problema distinto del Acero y del Hierro: **da demasiado**. Ver a todos a través de las paredes a 110 m hace que escuchar sobre, que el sigilo se juegue desde un radar y que la bruma, el pilar visual, desaparezca. La propuesta no le quita poder: lo reparte.
- **Encendido**, el Estaño lee la bruma y lo que tienes delante, y te enseña tu propio ruido.
- **Escuchando**, quieto y vulnerable a los ruidos fuertes, oyes a quien se mueve detrás de los muros.

Así el Estaño vuelve a ser el sentido de un Tineye del canon, con el arma canónica en su contra, y la decisión del director, «como TLOU2», se cumple al pie de la letra.

Hay dos cosas que hacer antes de seguir:
1. Que el director decida las cinco preguntas de arriba.
2. Medir en la HD 620 el coste del sombreador de siluetas (la lectura de profundidad) con 0 y 4 siluetas.
