# Economía de frascos (investigación, 2026-12-10)

Encargo del director: el refugio **no** rellena los frascos; cada metal tiene su frasco (Acero y Hierro comparten
uno); un frasco llena su barra al máximo; el de Peltre además cura el 40 %. Hay que diseñar de dónde salen.
Solo investigación: nada de código.

Datos de partida (de `00_DECISIONES.md` y `research_notes/Peltre frente a juegos de éxito/frascos_duraciones_y_curacion.md`):
- Tope 10 por tipo (20 con mejoras). Se empieza con Peltre 4, Estaño 2, Acero+Hierro 2.
- Barra llena: Peltre ≈ 4 min encendido (0,4 u/s); Estaño ≈ 14 min (0,12 u/s). Acero e Hierro siguen infinitos.
- Curar gasta 0,5 u de Peltre por punto de vida. Sin Peltre no hay curación.
- 100 monedas en la bolsa. Son **munición de Acero**: se lanzan y se recogen.

Fuentes: coppermind.net (incluida la página «Vial») devolvió **403**. No se ha intentado saltar el bloqueo: lo que
depende de ella queda **sin verificar**. Lo marcado «verificado» se ha leído en la página citada.

---

## 1. Canon (era 1): de dónde sacan los frascos los alománticos

| Afirmación | Estado | Fuente |
|---|---|---|
| Un frasco es alcohol con copos de metal; el de Vin lleva dos metales mezclados | Verificado (nota previa) | *El Imperio Final*, cap. 3 |
| Se toma poco metal porque es venenoso. Los copos son un mal Ancla: si te pillan con frascos, das poca ventaja | Verificado | Anotación de *El Pozo*, cap. 8 (brandonsanderson.com/annotation-mistborn-2-chapter-eight/) |
| A veces se usa otro líquido, p. ej. aceite de bacalao | Sin verificar (resumen de Coppermind, 403) | Coppermind «Allomancy» |
| Una aleación con la mezcla equivocada te pone enfermo (Kelsier a Vin) | Sin verificar: solo un subrayado de lector en Goodreads, sin capítulo | goodreads.com/notes/123224254-mistborn |
| Durante el Colapso, Dockson manda a Spook a por «frascos de Clubs» | Sin verificar (fragmento de buscador de Coppermind «Dockson»/«Spook», 403) | Coppermind |
| La tienda de Clubs es la base de la banda; Dockson lleva las cuentas | Sin verificar (resumen de buscador) | Coppermind «Dockson» |
| Elend se traga el metal antes de la batalla; Vin bebe un frasco a mitad de combate | Verificado (nota previa) | *El Héroe de las Eras*, cap. 3 |
| OreSeur guarda el atium de Vin para que no se lo quiten | Verificado (nota previa) | *El Pozo*, cap. 2 |
| Moneda: «boxings» (oro) y «clips» (cobre); Kelsier y Vin empujan clips | De memoria, sin verificar | — |
| Los nobles con alomancia los compran; el Ministerio de Acero controla el atium | De memoria, sin verificar | — |

**Lo que NO se ha encontrado:** ningún texto sobre precios de frascos, boticarios que los vendan, obligadores que
los suministren ni contrabando de frascos. **Conclusión de diseño:** el canon solo fija que (a) los frascos los prepara
alguien de confianza (la banda, Clubs según el fragmento sin verificar), (b) la mezcla debe ser correcta y (c) se
llevan pocos encima. Un «contacto que prepara frascos» y «robar metal en bruto» son coherentes con el canon; un
precio concreto es invención nuestra.

---

## 2. Juegos de referencia

| Juego | Cómo se consiguen | Números | Opinión de crítica / jugadores |
|---|---|---|---|
| **Dishonored 1** | Botín del nivel + tienda de Piero (Hound Pits) y de Griff (solo misiones 2–3). El elixir de Sokolov se desbloquea al hallar un plano en *El médico real* | Elixir de vida **200 monedas** en Piero y en Griff; virote 20, virote somnífero 30, bala 30 (verificado, gamepressure.com/dishonored/merchants/zd43ea). Granny Rags no aparece como vendedora en esa página | No se halló crítica sobre escasez. De memoria (sin verificar): el jugador sigiloso acaba con monedas de sobra |
| **Hitman (2016–3)** | No hay economía: el equipo se desbloquea para siempre con la maestría de cada mapa y se elige en la carga inicial | Desbloqueos permanentes (verificado: notas del parche de nov. 2016, vía gameranx) | Si los consumibles se reponen en cada misión: sin verificar |
| **Thief Gold / Thief 2** | Tienda **entre misiones** con el oro robado; el nivel trae equipo; objetivo de botín por dificultad | *Thieves' Guild*: botín mínimo 1000 / 1500 / 2000 (normal/difícil/experto) de ≈ 2716 en el mapa (gamepressure) | Foro GOG: muchos fans ven la tienda «inútil» porque el equipo ya está en las misiones. Otra reseña: hay que hacer presupuesto. Opiniones divididas |
| **Thief (2014)** | Oro del botín. Mercader turbio: herramientas y baratijas. Reina de los Mendigos: mejoras de Concentración | Precios: sin verificar | **Verificado**, Engadget: «the economy (at least at the normal difficulty setting) is too giving… I was flush with cash after just a few side quests». El director, Nicolas Cantin, admitió que un sistema anterior «was breaking the economy system… not encouraging the stealing» (citado en el resumen del buscador; página original sin abrir) |
| **Mark of the Ninja** | Objetos limitados, salvo los cuchillos; se compran y mejoran con **honor** (puntuación, pergaminos, objetivos). Un traje no repone objetos en los puntos de control, lo que da a entender que el resto sí | Cifras: sin verificar | Puntos de control generosos. La escasez es por nivel, no entre niveles |
| **Deus Ex HR** | Barras de energía y comida: botín y tiendas. Solo se regenera la primera celda | — | Reseñas de usuarios (GameSpot, Giant Bomb): las barras recargan poco y un derribo cuesta una celda entera; espera de ~30 s entre derribos (blog Scientific Gamer). Opinión de jugadores, no consenso de la crítica |
| **Deus Ex MD** | Biocélulas: mundo, tiendas o fabricadas con piezas | Fabricar una cuesta **120 piezas** (gamepressure). Praxis en tienda ≈ 10 000 créditos cada kit, según una guía (TrueAchievements): sin verificar en el juego | Las piezas salen de registrar habitaciones: la exploración da recursos |
| **AC Black Flag** | Remedios: botín de enemigos o tienda; no se rellenan solos | Empiezas con 3 (dato del remaster *Resynced*, no del juego de 2013) | Sin crítica hallada |
| **AC Unity** | Pociones compradas y en cofres | Sin verificar | Sin verificar |
| **MGS V** | Recursos (Fulton de soldados y materiales), PIB por misiones; lanzamiento de suministros cuesta PIB | Sin cifras fiables | Foros de Steam: el PIB sobra pronto; «ilusión de economía» (opinión de jugadores) |
| **Sekiro** | Calabaza curativa: se rellena en el ídolo, 1 → 10 usos (verificado en nota previa). Píldoras: tienda y botín de enemigos | Píldoras: **80 sen** el lote; las fuentes no coinciden (×5 o ×8) | La calabaza fija es la red de seguridad y las píldoras son el extra escaso |
| **Ghost of Tsushima** | Curar gasta Determinación, que no se regenera sola: se gana en combate. Golpes de bambú suben el tope | — | Escasa al principio (guía de Twinfinite). No se halló crítica de «demasiado abundante» |

### Lecciones para Mistborn
1. **Abundancia = economía muerta** (Thief 2014, MGS V): si sobra el recurso, la tienda no decide nada. Hace falta
   un sumidero o un tope de existencias.
2. **Tienda que repite lo que ya da el nivel = tienda inútil** (Thief Gold, según el foro GOG). La tienda debe vender
   lo que el nivel **no** da en cantidad.
3. **Red de seguridad fija + extra escaso** (Sekiro: calabaza + píldoras; DXHR: primera celda). Aquí el director ya
   decidió que el refugio no rellena. Hace falta otra red contra la espiral sin Peltre.
4. **El recurso debe salir de la forma de jugar que se quiere premiar** (Mark of the Ninja: honor por puntuación de
   sigilo; Ghost: Determinación por combatir). Si los frascos caen de guardias muertos, se premia el combate.
5. **Coste visible antes de gastar** (DXHR, nota previa).

---

## 3. Opciones de economía

Supuestos: una noche ≈ 20 min de juego. Estaño encendido casi siempre: ≈ 1,5 frascos por noche. Peltre solo en
momentos de riesgo, más la curación: 1–3 frascos por noche. Acero+Hierro: 0 mientras sean infinitos.
**Problema a decidir:** las monedas son munición. Si se paga con ellas, comprar resta disparos. Se propone una
moneda aparte, los «boxings» (oro, no se lanza). Es coherente con el canon de memoria: los clips se lanzan.

### Opción A: solo botín (sin tienda)
- **Escondites fijos:** 6–8 por distrito (alijo de la banda, botica, despensa de noble). Cada uno da 1 frasco y se
  rellena cada 3 noches.
- **Botín en casas:** 1 frasco en ≈ 1 de cada 4 casas registradas. Peltre 40 %, Estaño 40 %, Acero+Hierro 20 %.
- **Guardias:** solo se les pueden **robar a hurtadillas** (sin detección), 15 % de llevar 1 frasco. Los guardias
  muertos o noqueados en combate no dan nada.
- Rendimiento esperado: 3–5 frascos por noche si se explora.
- **A favor:** premia explorar a oscuras y el robo sin ser visto (sigilo). Sin menú y sin moneda nueva.
- **En contra:** azar. Una mala racha deja sin Peltre y lleva a la espiral sin curación. Repetir zonas para
  «farmear» (lo que se le reprocha a Bloodborne; de memoria, sin verificar).

### Opción B: contacto de la banda (tienda) con existencias limitadas
- El **boticario de la banda** (al estilo de Clubs) prepara frascos en el refugio. Se paga en boxings.
- Precios: Peltre **3**, Estaño **2**, Acero+Hierro **2** boxings.
- Existencias por noche: 3 de cada tipo. Las existencias limitadas evitan el «too giving» de Thief 2014.
- Ingresos: botín vendible de casas y misiones, ≈ 8–12 boxings por noche si se juega en sigilo. Por ser descubierto,
  −25 % del botín de la noche (el perista paga menos «mercancía caliente»).
- **Red de seguridad:** si empiezas la noche con 0 frascos de Peltre, el contacto te fía 1 gratis. Máximo 1 por
  noche.
- **A favor:** previsible y legible. Coste visible. El dinero sale de robar sin ser visto (sigilo > combate).
- **En contra:** otro menú y otra moneda. Si los ingresos se pasan, la tienda muere (Thief 2014, MGS V).

### Opción C: fabricación (polvo de metal + alcohol)
- Polvo de metal robado: herrerías, objetos de metal en casas, monedas de cobre fundidas. El alcohol sale de
  tabernas y bodegas. En el refugio, 1 polvo + 1 alcohol = 1 frasco (de su metal).
- Se encuentran 4–6 polvos y 3–4 alcoholes por noche.
- **A favor:** canónico (copos en alcohol; la mezcla correcta importa). Exploración con propósito.
- **En contra:** dos recursos más que contar, con riesgo de «busywork» (piezas de DXMD). Fabricar no añade sigilo.

### Recomendación: **B + escondites de A**, sin botín de guardias en combate
- **Fuente principal:** el contacto de la banda, con existencias limitadas y la red de seguridad de 1 Peltre fiado.
- **Fuente secundaria:** 4–6 escondites fijos por distrito, 1 frasco cada uno, que se reponen cada 3 noches. Están en
  sitios a los que se llega mejor sin ser visto (tejados, ventanas altas, con el Estaño). Esto premia sigilo y
  movimiento sin farmeo.
- Robar a un guardia **sin que te detecte**: 15 % de 1 frasco. Se refuerza el sigilo y no el combate.
- Bajar los topes: 10 por tipo es mucho si una noche da 3–6 frascos. Propuesta: **tope 6** (mejoras hasta 10).
  Con un tope de 10, el jugador acumula y la economía deja de decidir (lección 1).
- Mantener el inicio (Peltre 4, Estaño 2, Acero+Hierro 2). Cuando Acero e Hierro sean finitos, revisar su precio.
- Decisión para el director: ¿moneda aparte (boxings) o pagar con las monedas munición? Se recomienda moneda aparte,
  para no castigar a la vez la compra y el Acero.

---

## 4. Métricas candidatas
1. **Frascos bebidos por noche, por tipo.** Objetivo: Peltre 1–3, Estaño 1–2. Si la media de Peltre pasa de 4, el
   jugador vive en combate o la curación es cara.
2. **% de noches que terminan con 0 Peltre** (barra vacía y 0 frascos de Peltre). Objetivo < 10 %. Por encima hay
   riesgo de espiral sin curación.
3. **% de noches que terminan en el tope de algún frasco**, más el saldo neto (obtenidos − bebidos). Objetivo:
   tope < 15 % de noches y saldo entre 0 y +1. Por encima, la economía es «too giving».

Se registrarían por noche en el registro de partida. No existe aún: es una propuesta, no hay que programarlo ahora.

---

## 5. Sin verificar / pendiente
- Coppermind (403): aceite de bacalao, «frascos de Clubs» en el Colapso, papel de Dockson con los suministros.
- La cita de Kelsier sobre la aleación equivocada: solo un subrayado de Goodreads, sin capítulo.
- La moneda canónica (boxings y clips) y quién vende metales a los nobles: de memoria.
- **Ninguna fuente canónica da precios, boticarios, obligadores ni contrabando de frascos.**
- Dishonored: si Granny Rags vende algo y si el elixir sobra; no hay crítica hallada.
- Hitman: si los consumibles se reponen en cada misión.
- AC Unity: todo el sistema de pociones. Black Flag: la cifra de 3 remedios es del remaster.
- Sekiro: lote de píldoras ×5 o ×8 por 80 sen (las fuentes no coinciden).
- DXMD: precio del kit Praxis en el juego.
- Thief 2014: la frase de Cantin viene del resumen del buscador; no se abrió la página original.
- Bloodborne y el farmeo de viales: de memoria.
- Duración de una noche (20 min) y todo el consumo por noche: supuestos. Nada de esto se ha jugado ni medido.
