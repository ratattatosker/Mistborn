# Entradas: EMPUJAR una pieza apuntada frente a LANZAR una moneda (clic izquierdo y alrededores)

Fecha: 2026-12-09. Solo investigación; no se tocó el repo.
Complementa, sin repetir, `controles_contextuales.md` y `movimiento_apuntado.md` (carpeta «Acero frente a
juegos de éxito»). Lo que ya está allí (XAG 107 sobre acordes, mantener 2-3 s, alternar, remapeo; GAG sobre
mantener, acciones simultáneas y pausa de 0,5 s; AGI; quejas de AC y Shadow of War; tablas de teclas de
Dishonored, Hitman, Arkham, Jedi, Spider-Man; histéresis del autoapuntado por zonas) se da por sabido y
solo se enlaza.

Convención: [verificado: URL] = leí la página y lo dice. [sin verificar: motivo] = no pude leerlo o solo lo
dice un resumen de búsqueda. «(Inferido)» = razonamiento mío, sin fuente.

Datos fijos del encargo: métrica < 1 objetivo no deseado por minuto; a 20 m el casco de un guardia mide
~5 px de radio a 1080p con FOV vertical 60°. Un error de moneda a la cara mata y el cadáver da la alarma.

---

## 1. Tocar frente a mantener en el mismo botón

### 1.1 Umbrales por defecto en motores

| Motor | Tocar (tap) | Mantener (hold) | Otros | Fuente |
|---|---|---|---|---|
| Unity Input System | `defaultTapTime` = **0,2 s** (pulsar y soltar dentro de ese tiempo) | `defaultHoldTime` = **0,4 s** | SlowTap 0,5 s; MultiTap: 0,75 s entre toques; punto de pulsación 0,5 | [Unity, InputSettings](https://docs.unity3d.com/Packages/com.unity.inputsystem@1.11/api/UnityEngine.InputSystem.InputSettings.html) [verificado: https://docs.unity3d.com/Packages/com.unity.inputsystem@1.11/api/UnityEngine.InputSystem.InputSettings.html] |
| Unity: comportamiento | Tap se **cancela** si se mantiene ≥ duración («the tap was too slow») | Hold se dispara al cumplir el tiempo, **no al soltar** | Varias interacciones en un mismo binding: se evalúan **en orden**; solo una «conduce» la acción; si la primera cancela, la siguiente toma el relevo (ejemplo oficial «tap;slowTap»: tocar dispara, mantener carga) | [Unity, Interactions](https://docs.unity3d.com/Packages/com.unity.inputsystem@1.11/manual/Interactions.html) [verificado: https://docs.unity3d.com/Packages/com.unity.inputsystem@1.11/manual/Interactions.html] |
| Unreal Enhanced Input | `TapReleaseTimeThreshold`: «soltar dentro de este tiempo para que cuente como toque»; valor por defecto **no aparece** en la documentación | `UInputTriggerHold`: `HoldTimeThreshold = 1.0f` en el código que cita la documentación; `bIsOneShot = false` (sigue disparando cada fotograma salvo que se marque) | Existen «Hold And Release» (dispara al soltar tras el umbral) y «Chorded Action»; tipos Explicit / Implicit / Blocker | Hold: [Epic, Enhanced Input](https://dev.epicgames.com/documentation/en-us/unreal-engine/enhanced-input-in-unreal-engine) [verificado: https://dev.epicgames.com/documentation/en-us/unreal-engine/enhanced-input-in-unreal-engine]; Tap: [Epic, Python API InputTriggerTap](https://dev.epicgames.com/documentation/en-us/unreal-engine/python-api/class/InputTriggerTap) [verificado: https://dev.epicgames.com/documentation/en-us/unreal-engine/python-api/class/InputTriggerTap]; valor 0,2 s del tap [sin verificar: no figura en las páginas que leí] |
| Godot 4 | No hay. `InputEventAction` solo tiene `action`, `event_index`, `pressed`, `strength` | — | Hay que medir el tiempo entre pulsar y soltar (o usar un complemento de la Asset Library, p. ej. «Godot Timed Input») | [Godot, InputEventAction](https://docs.godotengine.org/en/stable/classes/class_inputeventaction.html) [verificado: https://docs.godotengine.org/en/stable/classes/class_inputeventaction.html]; complemento: [Asset Library](https://www.godotengine.org/asset-library/asset/3168) [sin verificar: solo resumen de búsqueda] |

### 1.2 Latencia que añade

- Si el mismo botón hace dos cosas según la duración, la acción de **tocar no puede salir al pulsar**: hay
  que esperar al soltar. Norm Nazaroff (pistola de plasma de Halo: toque = disparo, mantener = carga): el
  jugador medio tarda **al menos 100 ms** en levantar el dedo, y un jugador casual puede necesitar
  **hasta 200 ms** para elegir con intención mantener en lugar de tocar. — [Game Developer, Nazaroff 2011](https://gamedeveloper.com/design/opinion-dealing-with-designer-input-latency)
  [verificado: https://gamedeveloper.com/design/opinion-dealing-with-designer-input-latency]
- INVERSUS (Ryan Juckett): al añadir mantener para cargar, el disparo normal pasó a salir al soltar; estima
  **~0,15 s** extra, el juego «ganó una experiencia negativa de retraso percibido»; lo suavizaron haciendo
  salir el proyectil desde la posición del momento de pulsar, y aun así «no se siente tan ágil como
  disparar al pulsar, pero se acerca mucho». — [Game Developer, Juckett](https://gamedeveloper.com/design/reducing-perceived-attack-delay-in-inversus)
  [verificado: https://gamedeveloper.com/design/reducing-perceived-attack-delay-in-inversus]
- Dark Souls: tocar = esquivar, mantener = correr; la esquiva sale al soltar, «lo que algunos llaman input
  lag» (usuario de foro, no Fromsoftware). — [Foro de Unreal](https://forums.unrealengine.com/t/distinguish-between-press-and-hold/2276656/2)
  [verificado: https://forums.unrealengine.com/t/distinguish-between-press-and-hold/2276656/2]
- XAG 107 recomienda activar al **soltar** (up event) para poder cancelar moviendo el puntero fuera, pero
  admite que activar al pulsar es esencial en casos como «disparar un arma». — [Microsoft Learn, XAG 107](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/107)
  [verificado: https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/107]
  (Nota: las notas previas ya recogían el «activar al soltar»; lo nuevo aquí es la excepción del arma.)

### 1.3 Errores típicos

- **Toque largo leído como mantener** y al revés: el umbral fijo no sirve igual a todos (100 a 200 ms de
  Nazaroff). En Unity, si el jugador suelta entre 0,2 y 0,4 s no pasa nada con «tap;hold» (zona muerta).
  (Inferido a partir de los valores por defecto de Unity.)
- **Dos verbos en el mismo botón con aviso tardío:** en Dishonored, bloquear y estrangular comparten botón
  («block and choke are bound to the same button») y un jugador se quejaba de bloquear sin querer; otro le
  responde que pulsaba antes de que saliera el aviso y sin agacharse. — [Steam, Dishonored](https://steamcommunity.com/app/205100/discussions/0/3110268136050367142)
  [verificado: https://steamcommunity.com/app/205100/discussions/0/3110268136050367142]
- **Error de captura (Norman 1981):** si una secuencia se parece a otra más frecuente, la más practicada
  «captura» el control. Aplicado aquí: si casi siempre se toca, el toque se cuela cuando se quería
  mantener. — [Norman, «Categorization of Action Slips», Psychological Review 88(1)](https://ocw.tudelft.nl/wp-content/uploads/385f43617465676f72697a6174696f6e206f6620616374696f6e20736c697073.pdf)
  [verificado: https://ocw.tudelft.nl/wp-content/uploads/385f43617465676f72697a6174696f6e206f6620616374696f6e20736c697073.pdf — tabla 1]

### 1.4 Accesibilidad (solo lo que no estaba en las notas previas)

- XAG 107: Gears 5 deja elegir «mantener» o «toques rápidos»; nota: **tanto los toques rápidos como mantener
  mucho rato** cuestan a jugadores con movilidad reducida; lo mejor es una tercera vía que no dependa de
  ninguno. — [Microsoft Learn, XAG 107](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/107)
  [verificado: https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/107]
- XAG 107 (móvil, pero el principio vale): ofrecer **cancelar** (arrastrar fuera, icono de cancelar como en
  Diablo Immortal) o **deshacer**. — misma página [verificado: https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/107]
- GAG (Motor, avanzado): «no hacer esencial la temporización precisa». — [GAG, lista completa](https://gameaccessibilityguidelines.com/full-list/)
  [verificado: https://gameaccessibilityguidelines.com/full-list/]. GAG **no tiene** pauta propia sobre
  modos, confirmación ni deshacer (la lista completa no las incluye) [verificado: misma URL].
- AbleGamers: no encontré una pauta propia sobre tocar/mantener [sin verificar: no busqué a fondo su sitio;
  las notas previas tampoco la citan].
- (Inferido) Consecuencia práctica: si se usa tocar/mantener, el umbral debe ser **ajustable** y debe
  existir una alternativa sin temporización (tecla separada remapeable).

### 1.5 Juegos con verbo letal y no letal en tocar/mantener

- **Deus Ex: Human Revolution:** derribo cuerpo a cuerpo, «toca el botón para dejarlos inconscientes,
  mantenlo para matarlos». **Letal en mantener, no letal en tocar.** — [PC Gamer, avance DXHR](https://www.pcgamer.com/deus-ex-human-revolution-preview-2/)
  [verificado: https://www.pcgamer.com/deus-ex-human-revolution-preview-2/ (leído con curl; texto del autor)].
  Mankind Divided repite la división [sin verificar: Prima Games devolvió 403].
- **Dishonored:** «bloquear / estrangular (mantener)»: el no letal se mantiene; matar es el ataque normal
  (otro botón). — [GamePressure, controles PC](https://www.gamepressure.com/dishonored/pc/zc43da)
  [verificado: https://www.gamepressure.com/dishonored/pc/zc43da]
- **Halo, pistola de plasma:** toque = disparo, mantener = disparo cargado (ambos letales; sirve como caso
  de latencia). — Nazaroff [verificado: arriba].
- (Inferido) El patrón de DXHR es el que mejor encaja con la métrica: el verbo **grave** exige el gesto
  **más deliberado** y el error por «soltar antes» cae del lado inocuo.

---

## 2. Modos o «munición» seleccionada (rueda o tecla)

### 2.1 Literatura

- **Norman (1981):** el *error de modo* es una «clasificación errónea de la situación»: la acción es la
  correcta para la situación que el usuario cree, no para la real; ejemplos de editores con modo texto y
  modo orden. Junto a él define el *error de descripción*: especificación ambigua de la intención que
  lleva a actuar sobre el **objeto equivocado** parecido (tapa del azúcar en la taza). — [Norman 1981](https://ocw.tudelft.nl/wp-content/uploads/385f43617465676f72697a6174696f6e206f6620616374696f6e20736c697073.pdf)
  [verificado: https://ocw.tudelft.nl/wp-content/uploads/385f43617465676f72697a6174696f6e206f6620616374696f6e20736c697073.pdf]
  (Inferido) Para Mistborn: «moneda cuando creía estar en empuje» es error de modo; «moneda a la cara
  cuando apuntaba al casco» es error de descripción. Piden remedios distintos.
- **Raskin (The Humane Interface, 2000), resumen de curso:** los modos cambian el efecto de acciones
  habituales; los indicadores de modo «ayudan, pero ni de lejos resuelven el problema»; los modos
  transitorios causan menos errores que los permanentes; **cuasimodos** (mantenidos con el cuerpo, como
  Shift): «por el estímulo constante de mantenerlo, los errores de modo son pocos». — [Brown CS092, notas sobre Raskin](https://cs.brown.edu/courses/csci0920/2005/bell.raskin.pdf)
  [verificado: https://cs.brown.edu/courses/csci0920/2005/bell.raskin.pdf]. Regla: eliminar modos; si no se
  puede, convertirlos en cuasimodos. — [Raskin Center](https://www.raskincenter.org/rchi/core-principles)
  [verificado: https://www.raskincenter.org/rchi/core-principles]. El libro original [sin verificar: no leído].
- **Sellen, Kurtenbach y Buxton (HCI, 1992):** tanto la señal kinestésica (pedal) como la visual reducen
  errores de modo; la kinestésica **más**, y con menos carga cognitiva; un pedal **sin enclavamiento** (hay
  que mantenerlo) informa mejor del modo que uno enclavado: «los modos mantenidos por el usuario previenen
  errores de modo mejor que los mantenidos por el sistema». — [Autodesk Research, resumen](https://research.autodesk.com/publications/the-prevention-of-mode-errors-through-sensory-feedback)
  [verificado: https://research.autodesk.com/publications/the-prevention-of-mode-errors-through-sensory-feedback]
- Casos graves de error de modo (aviación, Air France 447, Asiana 214) en la página de modos de Wikipedia. —
  [Wikipedia, Mode (user interface)](https://en.wikipedia.org/wiki/Mode_(user_interface))
  [verificado: https://en.wikipedia.org/wiki/Mode_(user_interface)]

### 2.2 Juegos

- **Thief (remasterización de Nightdive, 2026):** en el original se recorrían las herramientas con Tab
  cuando no se recordaba el atajo; el remaster añade rueda de armas opcional («no te obligamos a usarla»);
  Grayshon: «lo primero que quise fue introducir una rueda de armas». — [PC Gamer](https://www.pcgamer.com/games/sim/nightdives-thief-remaster-is-adding-a-weapon-wheel-and-other-ui-changes-but-were-not-forcing-you-to-use-it/)
  [verificado: https://www.pcgamer.com/games/sim/nightdives-thief-remaster-is-adding-a-weapon-wheel-and-other-ui-changes-but-were-not-forcing-you-to-use-it/ (leído con curl)].
  La cita de un jugador que no quiere «equipar sin querer una flecha de fuego» viene solo del resumen de
  búsqueda [sin verificar: no la encontré en el texto descargado].
- **Thief (2014):** flechas de agua y punta ancha en los botones de cambio rápido por defecto; se puede
  cambiar de flecha con el arco tensado. [sin verificar: GameSkinny devolvió 403; solo resumen de búsqueda].
- **Dishonored:** virote normal, incendiario y dardo somnífero, con rueda y atajos (tabla de las notas
  previas). Un dardo puede matar si el objetivo cae desde altura o se ahoga; el juego avisa en pantalla de
  una muerte accidental. [sin verificar: solo resumen de búsqueda de un foro de Steam y Fandom (403)].
- No encontré quejas documentadas de «disparé el virote letal por tener elegida la munición equivocada» en
  Dishonored ni Thief [sin verificar: búsqueda sin resultados; no prueba que no existan].

### 2.3 Cómo enseñan el modo (y su límite)

- (Inferido, de Raskin y Sellen) Icono en esquina = indicador visual lejos del foco de atención, el más
  débil. Mejor: cambiar **la propia retícula** (forma y color) y el objeto resaltado, porque ahí mira el
  jugador; mejor aún: que el modo dependa de una tecla **mantenida** (cuasimodo).
- Las notas previas ya registran el icono fijo de alternar en Spider-Man Remastered PC.

---

## 3. Acción contextual según lo que hay bajo la retícula

### 3.1 Problemas documentados

- Ya cubiertos en `controles_contextuales.md` §1-2 (AC: perfil alto que salta/agarra lo que no se quería;
  Shadow of War: botón de acción «demasiado sensible» con lo que puede agarrar o fijar). No se repiten.
- Encaje teórico: es el **error de descripción** de Norman (objetos parecidos y cercanos) más el
  desplazamiento del candidato elegido entre fotogramas. — [Norman 1981](https://ocw.tudelft.nl/wp-content/uploads/385f43617465676f72697a6174696f6e206f6620616374696f6e20736c697073.pdf)
  [verificado: https://ocw.tudelft.nl/wp-content/uploads/385f43617465676f72697a6174696f6e206f6620616374696f6e20736c697073.pdf]

### 3.2 Técnicas de mitigación con fuente

| Técnica | Ejemplo | Fuente |
|---|---|---|
| **Priorizar** con lista ordenada y filtros | Unity XR Interaction Toolkit: lista de objetivos válidos ordenada por prioridad; por defecto el más cercano; ampliable con «Target filters» | [Unity XRI, arquitectura](https://docs.unity3d.com/Packages/com.unity.xr.interaction.toolkit@3.0/manual/architecture.html) [verificado: https://docs.unity3d.com/Packages/com.unity.xr.interaction.toolkit@3.0/manual/architecture.html] |
| **Histéresis / continuidad** | Mismo toolkit: los grupos «priorizan la selección continua»: quien ya interactuaba el fotograma anterior gana aunque aparezca otro de más prioridad | misma URL [verificado] |
| **Prioridad a la zona crítica dentro de un círculo pequeño** | Witchfire: círculos de magnetismo pegados al arma; dentro del más pequeño, la cabeza manda; la «pegajosidad» (frenar la mira) solo con mando, la magnetismo de bala también con ratón | [The Astronauts, Witchfire aim assist](https://www.theastronauts.com/2019/02/witchfire-aim-assist) [verificado: https://www.theastronauts.com/2019/02/witchfire-aim-assist] |
| **Hover antes de seleccionar** (ver el objetivo antes de pulsar) | Unity XRI separa «hover» (objetivo válido) de «select» (pulsar) | [Unity XRI](https://docs.unity3d.com/Packages/com.unity.xr.interaction.toolkit@3.0/manual/architecture.html) [verificado: resumen de búsqueda + página de arquitectura] |
| **Ventana de cancelación** | XAG 107: activar al soltar; mover fuera antes de soltar cancela; si no hay cancelar, deshacer | [XAG 107](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/107) [verificado] |
| **Etiqueta de verbo antes de pulsar** | DXHR: el aviso dice «tocar = noquear, mantener = matar» | [PC Gamer](https://www.pcgamer.com/deus-ex-human-revolution-preview-2/) [verificado] |
| **Confirmación** | No encontré un juego de sigilo que pida confirmar un disparo letal [sin verificar: búsqueda sin resultados] | — |

(Inferido) Orden de eficacia esperable para la métrica: separar el verbo letal en otra entrada > histéresis
+ etiqueta en retícula > priorizar > ventana de cancelación > confirmación (la confirmación rompe el ritmo
de sigilo y se aprende a saltarla: es otro error de captura).

---

## 4. Precisión de apuntado

### 4.1 Geometría del caso (cálculo propio)

FOV vertical 60°, 1080 px → foco = 540 / tan 30° ≈ 935 px → **~16,3 px por grado** en el centro.

| Distancia | Objeto de 0,20 m | Objeto de 0,25 m |
|---|---|---|
| 5 m | 2,29° ≈ 37 px | 2,86° ≈ 47 px |
| 10 m | 1,15° ≈ 19 px | 1,43° ≈ 23 px |
| 20 m | **0,57° ≈ 9 px** (cuadra con los ~5 px de radio medidos) | 0,72° ≈ 12 px |
| 30 m | 0,38° ≈ 6 px | 0,48° ≈ 8 px |

Con sensibilidad de 30 cm/360°, 0,6° son **0,5 mm** de mano (20 cm/360°: 0,33 mm; 80 cm/360°: 1,3 mm).
Casco y cara de un mismo guardia están a **pocos píxeles** a 20 m.

### 4.2 Lo que dicen los estudios

- **Fitts vale en primera persona:** rotar la vista para centrar el objetivo se ajusta bien a la ley de
  Fitts, con métricas parecidas al apuntado clásico (Looser, Cockburn y Savage, BCS HCI 2005). —
  [Cockburn, PDF](https://csse.canterbury.ac.nz/andrew.cockburn/papers/fitts-game.pdf)
  [sin verificar: solo resumen de búsqueda del resumen del artículo]
- **Objetivos pequeños se salen de Fitts:** Chapuis y Dragicevic (TOCHI 2011) confirman una «fuerte
  desviación» de Fitts con objetivos pequeños y ratón; tanto el tamaño motor como el visual limitan;
  según Browning (Carleton), el rendimiento empeora con objetivos **de 4 px o menos**. —
  [Browning, «Screen Scaling», PDF](https://www.csit.carleton.ca/~rteather/pdfs/Screen_Scale.pdf)
  [verificado: https://www.csit.carleton.ca/~rteather/pdfs/Screen_Scale.pdf — es cita de segunda mano];
  original [sin verificar: pagoda.lri.fr no resuelve desde esta sesión; HAL no leído]
- **El tamaño pesa más que la distancia en la tasa de error:** Wobbrock et al. (CHI 2008) derivan un
  modelo de tasa de error a partir de Fitts (R² = 0,959) y ven que W influye más que A en el error. —
  [Wobbrock et al., PDF](https://faculty.washington.edu/wobbrock/pubs/chi-08.01.pdf)
  [sin verificar: solo resumen de búsqueda]. El estándar ISO/Fitts define la anchura efectiva para un
  **4 % de fallos** [sin verificar: resumen de búsqueda de arXiv 2505.03027].
- **FPS con ratón (NVIDIA, Boudaoud et al. 2022):** objetivos de 0,57°, 1,15°, 2,29°, 4,59°, 9,15°
  (8 a 122 px a 1080p y FOV 103°); la mayoría mantuvo **más del 85 % de aciertos** en casi todas las
  sensibilidades; rango óptimo 20-80 cm/360°, preferencias en torno a 30 cm/360°. El artículo **no da**
  aciertos por tamaño. — [arXiv 2203.12050](https://ar5iv.labs.arxiv.org/html/2203.12050)
  [verificado: https://ar5iv.labs.arxiv.org/html/2203.12050]
  (Inferido) El casco a 20 m (≈0,6°) es el objetivo **más pequeño** de ese estudio; ahí un 85 % global de
  aciertos implica fallos del orden de uno de cada siete o peor en los pequeños.
- **Cabezas en shooters:** CS2 agrandó la caja de la cabeza un ~4-20 % según modelo respecto a CS:GO
  (análisis de un aficionado, Ansimist). [sin verificar: solo resumen de búsqueda de Fragster]. No hallé
  medidas oficiales en unidades.

### 4.3 Mando: ayuda al apuntado

- Witchfire: «pegajosidad» solo para mando; magnetismo de bala para ambos; fuerza según arma y distancia,
  cae rápido fuera del alcance eficaz. — [The Astronauts](https://www.theastronauts.com/2019/02/witchfire-aim-assist)
  [verificado: https://www.theastronauts.com/2019/02/witchfire-aim-assist]
- Halo: «magnetismo» (fricción) solo con mando y autoapuntado (desvío de bala) dentro del alcance de
  «retícula roja». [sin verificar: Halopedia, solo resumen de búsqueda]
- GAG (intermedio): incluir modos de asistencia como autoapuntado. — [GAG, lista](https://gameaccessibilityguidelines.com/full-list/)
  [verificado: https://gameaccessibilityguidelines.com/full-list/]
- Histéresis por zonas en autoapuntado: ya en `movimiento_apuntado.md`.

### 4.4 Consecuencia para la métrica (inferido)

- Métrica: < 1 objetivo no deseado/min. Si el jugador hace N clics de Acero por minuto, la tasa de error
  por clic debe ser < 1/N (10 clics/min → < 10 %; 30 → < 3,3 %). Para la moneda letal el coste es mayor
  (alarma), así que conviene un margen muy por debajo.
- A ≤ 10 px (≥ 20 m) distinguir **casco de cara** con el ratón queda en la zona de error alto de los
  estudios; con mando sin ayuda, peor. Elegir el verbo **por la parte** apuntada a esa distancia no es
  fiable; elegirlo por **la entrada** sí.

---

## 5. Esquemas propuestos (para que el director elija)

Leyenda de riesgo: error de modo (M), error de descripción/objetivo (D), error de temporización (T).

### A. Contextual por superficie, con etiqueta de verbo en la retícula
Clic izq.: casco/porra/objeto suelto → empujar; carne/cara/punto vacío → moneda. La retícula muestra
«EMPUJAR» o «MONEDA» antes de pulsar; histéresis de 150-250 ms en el cambio de etiqueta; ante duda, gana
empujar.
- Pros: un botón; sin modos; fácil de enseñar.
- Contras: a ≥ 15-20 m casco y cara están a pocos píxeles → error D directo a letal. Es el patrón de las
  quejas de AC y Shadow of War. La etiqueta llega tarde si se apunta y pulsa a la vez.
- Riesgo de acción no deseada: **alto** a distancia, bajo de cerca.
- Acordes: ninguno. Mando: igual (RT); necesita ayuda al apuntado que priorice el metal → aún más moneda
  «robada» por el empuje (o al revés).

### B. Tocar = moneda, mantener = empujar (con línea azul)
- Pros: un botón; mantener muestra la línea azul antes de empujar (vista previa).
- Contras: el verbo letal está en el gesto **rápido**: soltar antes de tiempo lanza una moneda. Moneda con
  latencia de suelta (~100-200 ms). Va contra el patrón de DXHR.
- Riesgo: **alto** en T (el error cae del lado letal).
- Acordes: ninguno. Mando: RT tocar/mantener; umbral ajustable obligatorio.

### B'. Tocar = empujar, mantener = apuntar moneda y soltar = lanzar (cancela con clic der. o X)
- Pros: el letal exige el gesto deliberado (como DXHR); soltar antes de tiempo → solo un empuje no letal;
  mantener enseña trayectoria y punto de impacto (como el apuntar-lanzar de Hitman de las notas previas);
  cancelar antes de soltar (XAG 107).
- Contras: el empuje sale al soltar (+100-200 ms); umbral 0,3-0,4 s (Unity usa 0,4 s) retrasa la moneda;
  un toque de empuje que se alarga entra en apuntado de moneda (mitigable: soltar sin haber movido nada y
  antes de que aparezca la trayectoria = empujar). Clic der. como cancelar choca con Hierro mientras se
  mantiene clic izq. (alternativa: X).
- Riesgo: **medio-bajo**; el residual es D (objetivo) en la moneda, mitigado por la vista previa.
- Acordes: «mantener izq. + der. = cancelar» es un acorde; debe tener alternativa (X). Mando: RT igual; B
  para cancelar.

### C. Moneda en su propia tecla; clic izq. siempre empuja
Candidatas: F o R (libres según el encargo); botón central y clic de rueda **no** (son «fijar»).
Recomendado: pulsar = lanzar al centro de la retícula; mantener = apuntar con trayectoria, soltar =
lanzar, X/clic der. = cancelar.
- Pros: **ni modo ni contexto**: el verbo lo decide la tecla (sin errores M ni T entre verbos); el
  empuje sale **al pulsar** (sin latencia). Remapeable por acción (XAG 107). Encaja con Hitman (lanzar en
  tecla aparte) y con Jedi: Survivor (empujar/atraer en teclas propias).
- Contras: una tecla más; la mano izquierda deja WASD para lanzar (F/R están cerca). Sigue el error D
  (moneda a la cara apuntando al casco) si la moneda sale al pulsar.
- Riesgo: **bajo** para verbo cruzado; el de objetivo depende de puntería.
- Acordes: ninguno. Mando: RB/R1 = moneda (pulsar/mantener para apuntar), RT = empujar, LT = Hierro.

### D. Foco (Ctrl) cambia el clic: sin Foco = moneda, con Foco = empujar (o al revés)
- Pros: un botón; con Ctrl **mantenido** es un cuasimodo (Raskin; Sellen: pocos errores de modo).
- Contras: con Ctrl en **alternar** (que la accesibilidad exige ofrecer) vuelve a ser un modo pleno → error
  M; un indicador visual «ayuda, pero no resuelve». Si sin Foco el clic es moneda, el estado por defecto es
  el letal.
- Riesgo: bajo con mantener, **medio-alto** con alternar.
- Acordes: Ctrl + clic (dos manos, aceptable en teclado); en mando LB/L3 + RT, acorde → necesita
  alternativa (XAG 107).

### E. Clic = moneda siempre; empujar solo con Foco / línea azul fijada
- Pros: el lanzamiento rápido siempre listo; empuje siempre con vista previa.
- Contras: el clic «por defecto» es el verbo letal; todo clic despistado, de prueba o por costumbre (otros
  juegos: clic = acción) mata. Contrario al patrón de DXHR y a la métrica.
- Riesgo: **alto**.
- Acordes: Foco + clic. Mando: LT/L3 + RT.

### F. (Variante de C) Moneda con «dos pasos» solo a distancia
Clic izq. = empujar; tecla de moneda: a menos de ~10 m lanza al pulsar; a más de ~15 m (≤ ~15 px de
objetivo) exige mantener y soltar con trayectoria visible.
- Pros: rapidez de cerca, seguridad donde los estudios dicen que se falla.
- Contras: regla oculta (dos comportamientos de una tecla según distancia: casi un modo); hay que
  enseñarla con la retícula.
- Riesgo: bajo. Mando: como C.

### Tabla resumen

| Esquema | Error principal | Riesgo letal no deseado | Latencia empujar | Latencia moneda | Teclas nuevas | Mando |
|---|---|---|---|---|---|---|
| A | D (casco/cara) | alto a distancia | 0 | 0 | 0 | RT + ayuda que puede empeorar D |
| B | T (soltar pronto) | alto | umbral (~0,4 s) | +0,1-0,2 s | 0 | RT tocar/mantener |
| B' | D en moneda | medio-bajo | +0,1-0,2 s | umbral + apuntar | 0 | RT tocar/mantener + B cancelar |
| C | D en moneda | bajo | 0 | 0 (o apuntar si mantiene) | 1 (F/R) | RB moneda |
| D | M si alterna | bajo/medio-alto | 0 | 0 | 0 | acorde LB + RT |
| E | captura/costumbre | alto | Foco | 0 | 0 | acorde |
| F | regla oculta | bajo | 0 | 0 cerca / apuntar lejos | 1 | RB |

### Recomendación (no es decisión)

1. **C** como esquema base: el verbo letal en su propia tecla remapeable; clic izq. = empujar al pulsar.
   Es el único que elimina a la vez error de modo y de temporización entre los dos verbos, y es el que mejor
   pasa a mando (RB). Añadir: mantener la tecla de moneda = trayectoria y punto de impacto con etiqueta
   «LETAL/RUIDO» según la zona; soltar lanza; X cancela.
2. **B'** como opción de control alternativa para quien quiera todo en un botón, con umbral ajustable
   (0,25-0,6 s, por defecto ~0,35-0,4 s) y la opción C siempre disponible (alternativa sin temporización,
   XAG 107 / GAG).
3. En cualquier esquema: histéresis del objetivo (Unity XRI: el elegido se mantiene), etiqueta de verbo
   **en la retícula**, prioridad del metal frente a la carne cuando la caja proyectada mide < ~15 px, y
   medir en pruebas la métrica por separado para «verbo equivocado» y «objetivo equivocado».
4. Evitar **B** y **E**: dejan el verbo letal en el gesto más fácil de hacer sin querer. **A** solo vale
   si la moneda no puede salir de él (A para empujar/objetos, moneda en C).

---

## Sin verificar

- Valor por defecto de `TapReleaseTimeThreshold` en Unreal (se suele citar 0,2 s): no aparece en las
  páginas de Epic que leí.
- Complemento «Godot Timed Input» y su funcionamiento: solo resumen de búsqueda.
- Tiempo por defecto de pulsación larga en Android (400/500 ms): no confirmado.
- Deus Ex: Mankind Divided tocar/mantener: Prima Games devolvió 403.
- Thief (2014), flechas en cambio rápido y cambio con el arco tensado: GameSkinny 403; Steam no leído.
- Cita del jugador sobre «equipar sin querer una flecha de fuego» (Thief remaster): no estaba en el texto
  descargado.
- Dishonored, dardo que mata al caer o ahogarse y aviso en pantalla: resumen de búsqueda; Fandom no leído.
- Looser, Cockburn y Savage 2005 (Fitts en FPS): solo resumen.
- Wobbrock et al. 2008 (modelo de error): solo resumen.
- Chapuis y Dragicevic 2011, datos originales: pagoda.lri.fr no resuelve en esta sesión; citado vía
  Browning.
- Anchura efectiva = 4 % de fallos: resumen de búsqueda (arXiv 2505.03027).
- Cajas de cabeza de CS2 (+4-20 %): análisis de aficionado vía Fragster, solo resumen.
- Halo, magnetismo y retícula roja: Halopedia, solo resumen.
- The Humane Interface (libro): usado vía notas de curso de Brown y el Raskin Center.
- AbleGamers: no encontré pauta específica sobre tocar/mantener ni modos.
- Juego de sigilo que pida confirmar un disparo letal: no encontrado.
- Quejas de «munición equivocada» en Dishonored/Thief: no encontradas (no prueba que no existan).
