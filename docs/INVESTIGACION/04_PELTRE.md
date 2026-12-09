# Convertir el Peltre en el metal de las manos

El Peltre de hoy solo mueve el cuerpo: andar ×1,3, correr ×1,5, saltar 3,7 m, recibir menos daño y curar 60 de vida en 5 s. Lo que el director le pide no existe:
- no hay derribo silencioso;
- no se pueden cargar ni esconder cuerpos;
- no hay combate cuerpo a cuerpo.

Además, el arrastre que el director quitó sigue en el código: correr 20 s con Peltre deja 8,4 s sin poder pasar de 3,6 m/s. Correr con Peltre también hace más ruido (pasos de 24 m en vez de 18 m). El frasco es único y da +45 a todos los metales.

La propuesta convierte el Peltre en **el metal de las manos**: lo que el jugador hace con el cuerpo de otro.

- **Derribo silencioso.** Con Peltre, el estrangulamiento dura 1,2 s; sin Peltre, 3,0 s. Desde arriba existe un derribo aéreo, que el salto de 3,7 m pone al alcance.
- **Cargar y esconder.** Con Peltre se carga a hombros a 3,5 m/s; sin Peltre solo se arrastra a 1,5 m/s.
- **Combate cuerpo a cuerpo.** Por contraataques, como Black Flag, pero con la ventana corta, la cadena corta y enemigos que no se contraatacan. Pelear en abierto debe costar más que el sigilo.
- **Sin arrastre.** El coste del Peltre pasa a ser el ruido al correr, dibujado en pantalla, y el gasto al usarlo. Es la misma regla de la rueda que el Acero y el Hierro: encendido gasta poco, usarlo gasta más.
- **Frascos.** Pasan a ser una bolsa común de cargas que se reparte en los refugios, como en Elden Ring. El de Peltre es el Estus: cura de golpe.

El canon no tiene derribos silenciosos ni cuerpos escondidos: el silencio de Vin es oficio, no Alomancia. Por eso los dos verbos se presentan como licencia del juego, apoyada en la fuerza y el equilibrio que el Peltre sí da.

Coste estimado en la HD 620: inferior a 0,1 ms por fotograma, sin contar las animaciones nuevas. Nada de esto se ha jugado.

> **Precedencia.** Manda `docs/INVESTIGACION/00_DECISIONES.md`; después `01_ACERO.md`, `02_HIERRO.md` y `03_ESTANO.md`; después, la biblia.
>
> Las medidas se tomaron con una sonda en el motor real (Godot 4.7.2 sin pantalla, rama `ccr-d9e3ccd1-sc3zzc`, commit 0705b98). El detalle está en `research_notes/Peltre frente a juegos de éxito/juego_actual_peltre.md`.
>
> Los números propuestos son **iniciales**: se ajustan al jugar.

## El Peltre actual corre y cura, pero no toca a nadie

Código: `scripts/metals/pewter_controller.gd`, `scripts/player/player_controller.gd`, `scripts/metals/player_vitals.gd`, `scripts/metals/flask_controller.gd` y `scripts/ai/guard.gd`.

| Tema | Hoy (medido) | Brecha principal | Propuesta | Prioridad | Coste HD 620 (estimado) |
|---|---|---|---|---|---|
| Arrastre | 20 s corriendo con Peltre → 8,4 s a ≤ 3,6 m/s; derrumbe de 35 de daño si se agota con tensión ≥ 25 | Contra la decisión «sin arrastre» | Se elimina; coste = ruido y gasto por uso | A | 0 |
| Derribo silencioso | No existe | Verbo central pedido por el director | Estrangular 1,2 s (Peltre) / 3,0 s; golpe seco; derribo aéreo | A | ≤ 0,02 ms |
| Cuerpos | No existen (los guardias solo quedan aturdidos o derribados) | No hay nada que esconder | Inconscientes y muertos persistentes; cargar, arrastrar, lanzar, esconder | A | ≤ 0,05 ms |
| Cuerpo a cuerpo | El jugador no ataca; el guardia golpea 22 (15,4 con Peltre), recarga 1,2 s | Sin combate | Contraataque de 0,30 s, cadena de 2, enemigos por tipo | B | ≤ 0,02 ms |
| Ruido | Correr con Peltre: pasos de 24 m (sin Peltre, 18 m); andar y agachado, igual | El Peltre empeora el sigilo al correr y no lo mejora en nada | Se mantiene como coste, dibujado; aterrizajes más suaves con Peltre | B | ≈ 0 |
| Curación | 40 → 100 de vida en 5 s gastando ~26 u | Compite con el frasco-Estus | El Peltre no cura (decidido); cura el frasco de Peltre | A | 0 |
| Gasto | 1 u/s encendido; R lo enciende | La rueda decidió «encendido poco, uso más» | 0,3 u/s encendido; gasto extra por correr, derribar, cargar y pelear | A | 0 |
| Frascos | Uno, 3 cargas, +45 a todos | Contra «cada metal su frasco» | Bolsa común de cargas repartida en los refugios; Peltre = Estus | A | 0 |

## Seis frentes del Peltre

Cada frente sigue el mismo orden: **Hoy · Canon y referentes · Brecha · Propuesta · Prioridad y coste**.
- **Prioridad:** A = antes de cualquier contenido nuevo; B = siguiente pase; C = con la progresión.
- **Coste:** es siempre una estimación sin medir para el i3-7100U + HD 620 a unos 720p y 60 FPS.
- **Fuentes:** están en `research_notes/Peltre frente a juegos de éxito/`: `peltre_canon.md`, `peltre_referentes.md` y `peltre_verificacion.md`, la ronda de comprobación contra las páginas completas.

### 1. Sin arrastre: el coste del Peltre es el ruido y el uso

**Hoy.**
- **Tensión.** Correr con Peltre suma 0,3 de tensión por segundo. Al apagarlo con tensión ≥ 4, empieza el arrastre: 1,6 s por punto de tensión, hasta 45 s.
- **Velocidad durante el arrastre.** Correr baja hasta ×0,45 y saltar hasta ×0,55.
- **Medido.** Tras 20 s corriendo, 8,4 s de arrastre con la carrera a 3,56 m/s.
- **Derrumbe.** Si el Peltre se agota con tensión ≥ 25, el cuerpo «se derrumba» con 35 de daño.

**Canon.**
- El arrastre de Peltre existe en el canon, pero Sanderson lo usa como recurso de guion para viajar (anotaciones de El Imperio Final, caps. 25 y 26).
- La resaca posterior es pasajera («Pewter drag?… It'll pass», MB1 al 70 %).
- El canon tiene otro coste para el Peltre: el dolor vuelve cuando se agota (El Imperio Final, cap. 3, ligado al fallo de la Suerte de Vin).

**Brecha.** El director decidió «sin arrastre, sin consecuencias a priori». El código lo contradice y además castiga correr, que es lo normal en una ciudad.

**Propuesta.**
- **Se eliminan** la tensión, el arrastre y el derrumbe (`strain`, `drag_*`, `crash_*`).
- **El coste del Peltre pasa a ser:**
  - **El ruido.** Correr con Peltre hace pasos de 24 m, frente a 18 m sin Peltre (medido). Con el Estaño encendido, ese anillo se dibuja (S-ES-05). Andar con Peltre hace el mismo ruido que andar sin él: 8 m.
  - **El gasto.** Ver el frente 6.
- **Agotarse con heridas** (canon «el dolor vuelve»). Si el Peltre se acaba con la vida por debajo del 30 %, la vista se nubla y el movimiento baja a ×0,8 durante 2 s. Es un aviso, no un castigo.

**Prioridad y coste.** A. Coste cero: se borra código.

### 2. Derribo silencioso: rápido con Peltre, posible sin él

**Hoy.** No existe.

**Canon.**
- No hay ningún derribo silencioso canónico, ni con Peltre ni sin él.
- El Peltre da fuerza, velocidad, equilibrio, reflejos y dureza: Kelsier lo explica en El Imperio Final, y lo confirman El Pozo de la Ascensión, caps. 1 y 2, y El Héroe de las Eras, cap. 3.
- Vin rompe un bastón de un puñetazo, maneja una espada de koloss de su altura y salta «thirteen feet» (unos 4 m; El Héroe de las Eras, cap. 3).
- El silencio de Vin es oficio, no Alomancia.

**Referentes.**
- Todos los juegos cobran el derribo en **tiempo o ruido**, no en recurso. Arkham separa el derribo silencioso, lento, del golpe que noquea, rápido y ruidoso. Dishonored deja elegir entre estrangular y matar (sin verificar).
- **Ghost of Tsushima** encadena asesinatos con una mejora (+2).
- **Hitman III:** un cuerpo a la vista alerta a guardias, personal y civiles.

**Brecha.** El verbo de sigilo que el director pidió no existe.

**Propuesta.** Condición: el guardia no te ha detectado y estás detrás de él o encima.

| Acción | Sin Peltre | Con Peltre | Resultado |
|---|---|---|---|
| Estrangular | 3,0 s, ruido 2 m | 1,2 s, ruido 2 m | Inconsciente |
| Golpe seco | 0,6 s, ruido 10 m | 0,6 s, ruido 6 m | Inconsciente |
| Derribo aéreo (desde ≥ 2,5 m) | — | 0,8 s, ruido 4 m | Inconsciente |
| Cadena | — | +1 guardia a ≤ 3 m tras un golpe seco o aéreo (máximo 2 en total) | Inconsciente |

- **Alcance para empezar:** 1,5 m sin Peltre y 2,0 m con Peltre.
- **Testigos:** cualquier guardia con línea de visión al derribo a ≤ 15 m lo ve, aunque no haga ruido. Si te ven a mitad, el derribo se cancela y el guardia pasa a alerta.
- **Matar con las manos** no se propone: matar va con la moneda (S-AC-10). Si el director quiere un derribo letal, sería el estrangulamiento mantenido 1 s más.

**Prioridad y coste.** A. ≤ 0,02 ms: una comprobación de cono y distancia sobre el guardia más cercano. Las animaciones (estrangular, golpe, caída desde arriba) son trabajo de arte y no cuentan aquí.

### 3. Cuerpos: cargar, arrastrar, lanzar y esconder

**Hoy.** No hay cuerpos. Los guardias quedan aturdidos (1,2–3 s) o derribados (2,5 s) y se levantan. `01_ACERO.md` ya pidió los cadáveres y la alarma por cadáver (S-AC-10).

**Canon.** No hay ejemplo canónico de ocultar cuerpos. El Peltre aguanta pesos y da equilibrio: es licencia del juego.

**Referentes.**
- **Hitman III:** 2 cuerpos por contenedor; un cuerpo a la vista alerta.
- **MGSV:** el desmayado acaba despertando.
- **Splinter Cell:** el cuerpo se deja en la sombra.
- **Mark of the Ninja:** el cuerpo se esconde en un armario.

**Brecha.** Sin cuerpos persistentes, «esconder cuerpos» no tiene objeto.

**Propuesta.**
- **Cuerpos persistentes.** Inconscientes (por derribo) y muertos (por moneda) se quedan donde caen toda la noche. Los inconscientes **no despiertan solos**. Un guardia que encuentra a uno lo despierta en 5 s.
- **Cargar y arrastrar:**
  - Sin Peltre, se **arrastra** a 1,5 m/s con 4 m de ruido.
  - Con Peltre, se **carga a hombros** a 3,5 m/s, sin correr ni saltar, con el ruido de andar.
  - Coger cuesta 0,6 s; soltar, 0,3 s.
- **Lanzar (con Peltre).** Hasta 5 m. El golpe del cuerpo hace ruido de 8 m: sirve como distracción.
- **Escondites:** contenedores (máximo 2 cuerpos), zonas de oscuridad total, el canal o tejados fuera de la vista de las patrullas.
- **Detección del cuerpo.** Un guardia lo detecta con la misma regla de luz y cono de visión con que detecta al jugador quieto.
- **Cuerpo encontrado.** Búsqueda de 45 s en un radio de 20 m. Si es un muerto, alarma (S-AC-10). El mismo guardia no vuelve a reaccionar a ese cuerpo.

**Prioridad y coste.** A (cuerpos persistentes, cargar y esconder) y B (lanzar). Coste ≤ 0,05 ms: hasta 20 cuerpos con colisión simple, sin física de muñeco en reposo. En la HD 620, un cuerpo es un guardia que ya no se anima: menos coste que el guardia vivo.

### 4. Cuerpo a cuerpo: Black Flag, pero corto

**Hoy.**
- El jugador no ataca.
- El guardia golpea 22 de daño, con 0,55 s de preparación y 1,2 s de recarga, y alcance de 1,7 m.
- Con Peltre, el jugador aguanta 7 golpes en vez de 5.

**Canon.**
- Los Thugs pelean con bastón y son rapidísimos.
- Vin gana moviéndose («Can't fight the Thugs… keep moving»), con dagas de obsidiana o de cristal.
- Hay patadas que lanzan a un Inquisidor y huesos rotos.
- Con Acero, el Peltre aguanta el tirón de los empujes (El Héroe de las Eras, cap. 3).

**Referentes.**
- **Black Flag (2013).** Combate por contraataques con una ventana que PC Gamer llama «absurdamente larga». Las cadenas barren al grupo.
- **Crítica de la saga.** Combate «demasiado fácil»: esperar el aviso y contraatacar.
- **Black Flag Resynced (julio de 2026; Ubisoft, 7 de julio; PC Gamer, 9 de julio).**
  - Barra de defensa, parada perfecta y cadena de hasta 4.
  - 6 tipos de enemigo; brutos y capitanes cortan la cadena.
  - El enemigo aprende si repites golpes (Ubisoft).

**Brecha.** No hay combate. Copiar el Black Flag de 2013 tal cual daría un combate fácil que le quitaría valor al sigilo.

**Propuesta.** «Como Black Flag», ajustado a un juego de sigilo. **Decidido:** el referente es el Black Flag de 2013 y es el modelo del **combate general del juego**, no solo del Peltre. Los números que siguen son el punto de partida, más exigentes que los de 2013 para que el combate no le quite valor al sigilo; se ajustan al jugar.

- **Contraataque.**
  - Aviso visible 0,6 s antes del golpe enemigo.
  - Ventana de 0,30 s con Peltre y 0,20 s sin él.
  - Con Peltre, el contraataque deja inconsciente a un soldado; sin Peltre, lo desarma.
- **Cadena.** Tras un contraataque, hasta 2 remates rápidos a ≤ 4 m.
- **Fichas de ataque.** Como mucho 2 enemigos atacan a la vez.
- **Enemigos:**
  - **Soldado:** se contraataca.
  - **Bruto** (Guardia pesado de 120 kg, Matón de Peltre): no se contraataca. Hay que esquivar o romper su guardia con 2 golpes cargados.
  - **Capitán:** corta la cadena y bloquea un combo repetido 3 veces.
  - **Tirador:** a distancia; lo resuelve el Acero.
- **Golpe cargado.** 0,5 s. Con Peltre rompe la guardia de todos salvo la del bruto.
- **Regla de diseño.** Contra 4 o más enemigos, la salida esperada es huir y volver al sigilo, no barrerlos. Es la misma regla que el canon: un Thug pierde ante la movilidad.

**Prioridad y coste.** B: después del sigilo. ≤ 0,02 ms, más las animaciones (trabajo de arte).

### 5. Frascos: una bolsa de cargas, el de Peltre es el Estus

**Hoy.** Un solo frasco, con 3 cargas (mejorable a 6), +45 a todos los metales. Beber dura 1,1 s, con el movimiento al ×0,35. Se recarga en los refugios y al morir.

**Canon.**
- En la era 1, los viales llevan metales en alcohol, a veces mezclados, y se beben en pleno combate.
- En la era 2 va un vial por metal en el cinturón.
- El vial rellena el metal, no la vida: la curación instantánea del Estus es licencia del juego.

**Referentes** (Dark Souls 1 y 3, Elden Ring):
- **Dark Souls 1:** de 5 a 20 cargas de Estus según la hoguera.
- **Dark Souls 3:** 15 cargas repartidas entre el Estus de vida y el de Ceniza (maná).
- **Elden Ring:** hasta 14 cargas repartidas en los lugares de gracia (el número inicial no está verificado).
- Las mejoras van por dos ejes: cargas y potencia.

**Brecha.** El director decidió «cada metal su frasco» y «el de Peltre como el Estus». Si se aplica a los ocho metales, son ocho contadores en pantalla.

**Propuesta.**
- **Bolsa común de cargas.** 4 al empezar (3 de Peltre y 1 libre) y máximo 12. El reparto entre frascos se hace **solo en los refugios**, nuestras hogueras (patrón de Dark Souls 3 y Elden Ring).
- **Frasco de Peltre = Estus.** Cura el **40 % de la vida** de golpe al terminar de beber (1,1 s; movimiento ×0,35) y rellena +30 u de Peltre.
- **Frascos de los demás metales.** Rellenan +50 u de su metal.
- **Ranuras activas: 3.** Peltre (fija) y 2 a elegir en el refugio. Así la pantalla y el reparto no crecen con cada metal.
- **Mejoras.** Por cargas (objeto raro) y por potencia (objeto común), como en Dark Souls 3.
- **Frascos sueltos en la ciudad.** Dan 1 carga a la bolsa.

**Prioridad y coste.** A. Coste cero.

### 6. Curación, gasto y entradas

**Hoy.**
- **Curación.** Con el Peltre encendido, 12 de vida/s gastando 0,35 u por punto. Sin Peltre, 1,5 de vida/s tras 6 s sin daño.
- **Gasto.** 1 u/s encendido.
- **Entradas.** R lo enciende y lo apaga.

**Canon.** Sanderson describe la curación del Peltre como «long term, quick healing… in a relative sort of way» (anotación de El Imperio Final, cap. 15). Es más aguantar que curar de golpe.

**Propuesta.**
- **Curación.** **Decidido: el Peltre no cura.** Curar es del frasco de Peltre (40 % de golpe). El Peltre solo reduce el daño recibido (×0,7).
- **Gasto** (regla de la rueda):
  - Encendido: 0,3 u/s.
  - Correr: +0,5 u/s.
  - Cada derribo o golpe cargado: 2 u.
  - Cargar un cuerpo: +0,3 u/s.
  - Unos 5 minutos encendido andando con una reserva llena.
- **Aterrizajes.** El equilibrio del Peltre reduce el ruido del aterrizaje al 60 %, una licencia apoyada en el canon del equilibrio. Es el único beneficio de sigilo que el Peltre da por sí mismo.
- **Entradas** (propuesta para `05_CONTROLES.md`):
  - **R deja de encender y apagar** el Peltre: pasa a la rueda.
  - **F (libre desde el Estaño) es la tecla del cuerpo:** derribar, coger o soltar un cuerpo. Como la tecla de interactuar de Assassin's Creed. **Superado por `05_CONTROLES.md`:** el contraataque va en R y los frascos se beben en la rueda.
  - **Clic izquierdo sin apuntar** a ≤ 2,5 m de un enemigo que te ha visto = golpe. Lejos de un enemigo sigue sin hacer nada (E-3).
  - **Lanzar un cuerpo:** apuntar (clic derecho) + F.

**Prioridad y coste.** A. Coste cero.

## Tres decisiones delegadas: sin matar con las manos, inconscientes que no despiertan solos, 3 ranuras de frasco

**Sin matar con las manos (decisión).** Matar ya tiene su verbo, la moneda por zona (S-AC-10), y su consecuencia: el cadáver da la alarma. Si las manos también mataran, el sigilo tendría dos formas de matar y ninguna de neutralizar en silencio. Se deja abierto un estrangulamiento letal (decisión 3).

**Los inconscientes no despiertan solos (decisión).** Encaja con «sin consecuencias» y da presión sin temporizador: el riesgo es que otro guardia los encuentre. En MGSV el desmayado despierta, pero allí el juego dura días; una noche en Luthadel es corta.

**Tres ranuras de frasco (decisión).** Ocho frascos independientes serían ocho contadores en un HUD que ya tiene metales, monedas y vida. Las 3 ranuras (Peltre fijo y 2 a elegir) mantienen el «cada metal su frasco» con una sola decisión en cada refugio.

## Decisiones para el director

Respondidas el 2026-12-09 (registradas en `00_DECISIONES.md`):
1. **Black Flag:** el de 2013, como modelo del combate general del juego.
2. **Curación:** el Peltre no cura; cura el frasco de Peltre.
3. **Matar con las manos:** no; los derribos solo dejan inconsciente.
4. **Frascos:** bolsa común con 3 ranuras activas, aprobada.

5. **Métricas:** aceptadas «derribos limpios ≥ 85 %» y «huida ≥ 60 %»; rechazada «cuerpos hallados 20–50 %».

## Cambios a la biblia, código a código

«CAMBIAR» sustituye el código entero; «NUEVO» lo crea.

### 06_PELTRE_ESTANO.md

**CAMBIAR** S-PE-01, S-PE-02 y S-PE-04; **NUEVO** S-PE-05 (derribos y cuerpos) y S-PE-06 (frascos). S-PE-03 (aterrizaje con moneda, decidido el 2026-12-08) no cambia: el 60 % de ruido al aterrizar con Peltre va en S-PE-02. Aplicado en la biblia.

### 03_REFERENCIAS.md

**AMPLIAR** R21 (combate de flujo libre) con Black Flag y Resynced, y R30 (Hitman) con los cuerpos en contenedores. **NUEVO** R41 (Estus de Dark Souls y Elden Ring).

### 09_CHECKLIST.md

**NUEVO** Q-A09 (ningún arrastre ni derrumbe del Peltre: tras 60 s corriendo con Peltre, al apagarlo la carrera sigue a ≥ 7,4 m/s) y Q-B15 (un derribo con Peltre a ≤ 2 m de un guardia desprevenido termina en ≤ 1,2 s sin alerta de guardias sin línea de visión).

## Tres métricas candidatas además de la fija

**La fija: menos de 1 objetivo no deseado por minuto.** Para el Peltre cuentan como no deseados un derribo que se inicia sobre un guardia distinto del marcado y un golpe que sale cuando se quería coger un cuerpo. Se mide con el registro por pulsación de F y del clic.

**Candidata 1 — Derribos limpios ≥ 85 %.** Porcentaje de derribos que terminan sin que ningún guardia pase a alerta en los 10 s siguientes. Mide si el derribo es un verbo de sigilo y no una lotería. Se mide en partidas grabadas.

**Candidata 2 — Cuerpos encontrados entre el 20 % y el 50 %.** Porcentaje de cuerpos (inconscientes o muertos) que un guardia encuentra en la misma noche. Por debajo del 20 %, esconder no importa; por encima del 50 %, no compensa derribar. Es el mismo principio que «muertes que acaban en alarma» de Acero.

**Candidata 3 — Combate abierto evitado: ≥ 60 % de las alertas acaban en huida y no en pelea.** Mide la regla de diseño «el combate abierto cuesta más que el sigilo». Se mide con el registro de estados de la IA.

## Lo que sigue sin verificar y sin probar

**Nada de este informe lo ha jugado una persona.** Las medidas vienen de una sonda sin pantalla. No hay animaciones de derribo, de carga ni de combate, así que los tiempos son de diseño, no de pantalla.

**Canon sin verificar** (detalle en `peltre_canon.md`): el extracto de la era 2 de Reactor; las cifras de fuerza («duplica o triplica», de la Coppermind, 403); Ham con bastón; las convalecencias de Vin; los «Pewterarm» de la era 2; el riesgo del aluminio y de los viales envenenados.

**Referentes sin verificar o sin cifras.** El «knockout smash» de Arkham (fandom, 403). Ningún juego publica la ventana de contraataque de Assassin's Creed, la duración del estrangulamiento de Dishonored, la de los derribos de Arkham, la velocidad de arrastre de Hitman ni el tiempo de beber el Estus. Todos los números de los frentes 2 a 4 son de diseño.

**Webs que rechazaron el acceso automático** (no se intentaron esquivar): coppermind.net, wob.coppermind.net, 17thshard.com, fandom.com, primagames.com, trueachievements.com y konami.com. wob.17thshard.com no respondió.

## Conclusión

El Acero tenía un problema de intención, el Hierro de llegada y el Estaño de exceso. **El Peltre tiene un problema de vacío**: hace al cuerpo más rápido, pero el cuerpo no tiene nada que hacer con otros cuerpos. La propuesta le da tres verbos y le quita uno:
- **Le da** derribar sin ruido, cargar lo derribado y pelear cuando todo falla.
- **Le quita** el arrastre que el director ya había rechazado.

El coste que queda es el ruido de correr y el gasto de usarlo, los dos visibles. El canon no da derribos ni cuerpos escondidos, pero sí la fuerza y el equilibrio que los hacen creíbles. Y da la lección que ordena el combate: un Thug pierde contra quien se mueve.

Hay dos cosas que hacer antes de seguir:
1. Que el director decida las cinco preguntas de arriba.
2. Prototipar el estrangulamiento y la carga con un guardia del juego, que es el corazón del sigilo del Peltre.
