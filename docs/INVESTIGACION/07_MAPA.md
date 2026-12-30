# El mapa: ¿da para un buen juego? (2026-12-30)

Pedido por el director: saber si la ciudad es lo bastante grande para las mecánicas, si se puede editar de forma sencilla
(por si algún día hay un editor), si casas y lugares son canónicos, y para qué sirve cada uno de los dos mapas de la tecla M.
Solo investigación: nada de esto está programado.

> **Superado en parte el mismo día.** El director quiere la ciudad el doble de larga, con unas 300 casas en las que se entra, y las
> doce fortalezas por dentro (`00_DECISIONES.md`, «Diez rondas»). El punto 1 ya no vale, y la sección 4 la sustituye
> `08_DOS_MAPAS.md`. Las medidas y el resto del canon siguen valiendo.

Medido sobre `assets/city/luthadel.json` y con el juego en marcha en el commit `4d8bb8c`. Lo que viene de la web lleva su
fuente al final; lo que no se pudo abrir está marcado.

## Respuesta corta

1. **Tamaño: el justo; no hay que ampliar.** Es algo mayor que la ciudad de Batman: Arkham City y se cruza entera volando en
   poco más de un minuto. Lo que falta no son metros, son interiores: de 3985 casas solo se entra en una.
2. **Editarla: hoy no es sencillo, y está cerca de serlo.** Toda la ciudad son datos y sale en segundos, pero un retoque
   pequeño mueve casas en toda la ciudad y en el editor de Godot no se ve nada. Lo primero se arregla con pocas líneas (probado
   en una copia).
3. **Canon: el plano, sí; los edificios, a medias.** Calles, puertas, río y barrios coinciden con el mapa oficial. Dos
   fortalezas tienen una forma que no les toca y faltan las comisarías aplacadoras y el Cantón de la Inquisición.
4. **Los dos mapas de M: hoy el azul es redundante.** Todo lo que se hace en él se hace también en el de tinta. La causa es
   que hay tanto metal que planear la ruta no es una decisión.

## 1. Tamaño

| | |
|---|---|
| Superficie dentro de la muralla | 1,45 km² (9 % es agua) |
| De punta a punta | 1,8 km |
| De alto | Casas de 2 a 6 plantas; chimeneas de 31 a 56 m; la aguja mayor de Kredik Shaw, 185 m |
| Cruzarla volando a 22 m/s (el robot hace de 19 a 25) | 1 min 23 s |
| Cruzarla corriendo (7,4 m/s) | 4 min 6 s |
| Entre dos puntos al azar | 610 m: 28 s volando, 83 s corriendo |
| Del punto donde estés al sitio reconocible más cercano (fortaleza, plaza, torre, puente o puerta) | 76 m, y nunca más de 268 m |

Comparada con otras ciudades de juego. Son estimaciones de prensa y aficionados, cada una con su método:

| Ciudad | Superficie | Cómo se recorre |
|---|---|---|
| Batman: Arkham City | alrededor de 1 km² * | Planeando |
| **Luthadel** | **1,45 km²** | **Volando** |
| Assassin's Creed Unity | 2,4 km² * | Trepando |
| Assassin's Creed Syndicate | 3,7 km² * | Trepando y en carro |
| Batman: Arkham Knight | unas cinco veces Arkham City * | Planeando y en coche |
| Marvel's Spider-Man (2018) | unos 12 km² * | Balanceándose |

\* Leído en el resultado del buscador; la página no se dejó abrir.

**Qué dicen los que ya lo hicieron.** Rocksteady presumía de lo contrario que los demás: no quería el mundo abierto más
grande, sino uno repleto de cosas en cada esquina *. El equipo de The Witcher 3 trabajaba con una regla: que cada 40 segundos
de camino aparezca algo que interese *. Luthadel la cumple de sobra para mirar (un sitio reconocible cada 3 o 4 segundos de vuelo) y no
la cumple para hacer. Los dos fracasos que más se parecen a nuestro riesgo son Mirror's Edge Catalyst, criticado por «un
mundo abierto estéril» pese a moverse de maravilla, y el centro de la ciudad de Thief (2014), criticado por estar partido en
zonas de carga *.

**Dónde está el hueco.**

| Qué se puede hacer | Cuánto hay |
|---|---|
| Golpe grande, con interior y varias entradas | 1 (Venture) |
| Encargos | 6 tipos, cada uno en tres barrios |
| Torres que dibujan un barrio | 15 |
| Mejoras de frasco escondidas | 3 |
| Arcones | 80, todos para esconder cuerpos; ninguno guarda nada |
| Edificios en los que se entra | 1, Venture. En Assassin's Creed Unity, uno de cada cuatro |

**Conclusión.** No ampliar. Un metro más de calle vuelve el vuelo más largo, no mejor. Lo que da juego es que lo que ya se ve
desde el aire tenga dentro algo que robar, y que cada barrio pida un metal distinto.

**Frente a los libros.** La ciudad real sería unas veinte veces mayor (uno o dos millones de habitantes según los
aficionados; el cálculo es mío, a la densidad de una ciudad antigua). La nuestra es la misma, encogida. Ningún juego de esta
lista la haría a tamaño real.

## 2. Editar la ciudad

**Cómo se hace hoy.** `tools/luthadel/trazado.py` guarda la forma en puntos: muralla, río, puertas, avenidas, fortalezas,
plazas y barrios. `plano.py` reparte las casas en 6 segundos y el juego levanta la ciudad en 4. Es una base muy buena para un
editor: toda la ciudad son datos, y no hay nada modelado a mano que rehacer.

**Lo que lo complica.**

| Problema | Medido | Causa |
|---|---|---|
| Un retoque pequeño remueve la ciudad entera | Mover la plaza del Comercio 13 m deja iguales el 13 % de las casas, y ni a más de 400 m pasan del 18 % | Todas las casas tiran del mismo dado, una detrás de otra. Si cambia una, cambian todas las siguientes |
| En el editor de Godot no se ve nada | `luthadel.tscn` tiene 2 nodos | La ciudad se levanta por código al empezar la partida |
| Cosas sueltas en el código | Refugios, vagonetas, mejoras, patio de Venture y ruidos llevan su sitio escrito en `luthadel_district.gd` | Se colocaron a mano |
| El dibujo del mapa se hace fuera del juego | `tinta.py`, 35 s, con Python | Se calcula una vez para que abrir el mapa no cueste |

**Tres caminos, de menos a más.**

1. **Que un cambio se quede en su sitio.** Cada manzana con su propio dado, sacado de su posición. Probado en una copia, con
   unas diez líneas en `plano.py`:

   | El mismo retoque | Casas que quedan idénticas, hoy | Con un dado por manzana |
   |---|---|---|
   | Mover 13 m la plaza del Comercio | 13 % | 91 % |
   | Agrandar 4 m la Fortaleza Tekiel | 38 % | 96 % |
   | Las que están a más de 400 m del retoque | 18 % | 99 % o más |

   En el juego hace falta lo mismo con las fachadas: hoy salen del número de la casa en la lista
   (`luthadel_district.gd`, `_build_houses`) y deben salir de su sitio. Al hacerlo, las casas de hoy cambian una vez; las
   calles grandes, las plazas y las fortalezas, no.
2. **Editor para el director, dentro de Godot.** Una escena con un marcador por fortaleza, plaza, torre, refugio, encargo y
   puesto de guardia. Se arrastran con el ratón, con deshacer incluido, y un botón rehace la ciudad. Aprovecha el editor que
   ya existe en vez de escribir otro. Pide sacar antes del código los sitios escritos a mano.
3. **Editor dentro del juego.** Volando, apuntas a una casa y la subes, la bajas, le cambias el tejado o la quitas; pones y
   quitas faroles. Se guarda como una capa de retoques encima del plano, así que nunca lo estropea.

**Otro punto de vista.** En un juego de sigilo lo que da ganas de editar no son las casas, son los golpes: elegir un edificio,
repartir guardias, faroles y puertas, poner el botín y pasarle el fichero a un amigo. Los encargos ya se montan solos en
cualquier barrio, así que ese editor está más cerca que el de casas y da más juego.

**Recomendado:** el 1 cuando toque volver a la ciudad, el 2 si el director quiere mover cosas él mismo, y el editor de golpes
en vez del 3.

## 3. Canon

Comparado con el mapa oficial de la era 1 (Isaac Stewart, 2014) y con las fichas de lectura de `docs/LORE/`.

**El plano coincide.** Colocado encima del mapa oficial, el desvío típico de los 21 lugares comprobados es de 8 m, y el de 11
de los 12 barrios, de menos de 25 m.

| Nombres | |
|---|---|
| Del mapa oficial | Las 8 puertas; 12 de los 15 barrios; Kredik Shaw; Guarnición; fortalezas Venture, Lekal, Hasting y Erikeller; plazas Ahlstrom y de la Fuente; Librería de Bilmes; calle Kenton; Muro Viejo; Guarida de Camon; Taller de Clubs; Mercado skaa; muelles; río Channerel |
| Casas de los libros, en un sitio inventado | Elariel, Tekiel, Buvidas y Urbain; Cantones de la Ortodoxia y de Recursos |
| Inventados | Barrio Noble, Altos de la Fuente, las plazas y avenidas con nombre de metal, plaza del Comercio y de los Recovecos |

El mapa oficial está dibujado después de la caída del Lord Legislador. El juego pasa antes, así que la plaza del
Superviviente es aquí la plaza de la Fuente, y el edificio de la Asamblea, el Cantón de Finanzas. Es la única pieza movida:
está a 134 m de su sitio.

| Edificio | En los libros | En el juego |
|---|---|---|
| Casas | De piedra y dos pisos; bloques skaa de cinco; tejado de arcilla o madera; negras de ceniza | De piedra y tejado con ceniza. Tres plantas de media: 2,6 en los barrios pobres y 3,7 en los ricos. Más altas a propósito: una caída corta no da velocidad |
| Kredik Shaw | Lanzas negras, unas rectas y otras retorcidas, algunas de acero, en una explanada vacía y sin muralla | Sí. 74 agujas, todas rectas |
| Venture | Bloque con contrafuertes, vidrieras altas iluminadas desde fuera, salón largo | A medias. Es la única con interior, pero le faltan el tejado de bronce, la pasarela de servicio, el balcón del ala sur y el invernadero |
| Hasting | La más alta. Torre redonda con seis alrededor, unidas por puentes colgantes, y el salón de baile arriba | La torre y las seis, sí. Faltan los puentes |
| Lekal | Salón en forma de pirámide, con cuatro filas de balcones hacia la punta | **No.** Es una copia de Venture más pequeña. La pirámide la tienen Tekiel y Erikeller |
| Elariel | Salón de una planta, aparte del resto, con las vidrieras en el techo | **No.** Es una copia de Hasting |
| Cantones | Edificios del Ministerio, cuatro | Tres e iguales entre sí. **Falta el de la Inquisición** |
| Comisarías aplacadoras | 34, con unos tres aplacadores y un buscador cada una | **Ninguna** |
| Fortalezas | Alrededor de una docena | 8, con tres formas repetidas |
| Muralla | Unos 30 m | 26 m |

**Lo que más juego daría de todo esto son las comisarías.** Puestos escondidos en casas corrientes desde los que aplacan al
barrio. Cerca de una pierdes las ganas de pelear; con Cobre no te afecta y con Bronce la encuentras. Es canon, cabe en la
ciudad de hoy, da una razón para usar los tres metales que menos se usan y es un interior pequeño que se repite.

## 4. Los dos mapas de M

| | Tinta | Azul (con Q) |
|---|---|---|
| Solo se ve ahí | Nombres de barrios y calles, barrios sin dibujar con su torre, notas de los encargos, barras que te quedan | La altura de las casas, cada metal encendido, la ciudad girando |
| Se ve en los dos | Refugios, encargos, objetivo, tu marca, tus barras, la ruta | Lo mismo |
| Se hace en los dos | Marcar, elegir encargo, clavar barras | Lo mismo |

**Veredicto: el de tinta tiene función; el azul, no.** Es bonito y ayuda a entender la altura, pero nadie necesita abrirlo.

**Por qué.** Se hizo para planear la ruta de metal en metal, y esa ruta no hay que planearla:

- Desde cualquier punto a la altura de los tejados hay 45 metales a tu alcance. En la peor décima parte de la ciudad, 27.
- Solo el 0,4 % de la ciudad tiene menos de cuatro, y casi todo es río.
- La ruta que calcula el juego es un 8 % más larga que la línea recta. En 600 viajes al azar, solo uno se quedó sin camino.

Es la consecuencia de pedir metal en casi todos los tejados, que era lo correcto para volar bien. Pero deja el mapa azul y
las barras de bronce resolviendo un problema que ya no existe.

**Tres salidas.**

1. **Que el azul enseñe el peligro y no el metal (recomendada).** En un juego de sigilo la pregunta no es dónde hay metal,
   sino desde dónde te ven. El Acero siente las corazas: el azul enseñaría rondas, vigías y lanzamonedas, y hasta dónde
   alcanzan. La ruta dejaría de ser la más corta para ser la menos vista. La tinta se queda con elegir y el azul con decidir
   por dónde. Se parece a una idea que el director vio el 23 de diciembre y no eligió (dejar dibujados los guardias
   espiados); la diferencia es que ahora se sabe que sin ella el azul no sirve.
2. **Una sola hoja con una lupa de Acero.** Sin segunda pantalla: mientras mantienes Q, un círculo alrededor del ratón se
   vuelve azul y levanta la ciudad en 3D sobre el papel. Menos función, pero ninguna redundancia, y conserva el 3D que
   gustó.
3. **Quitarlo.** Lo más barato. Se perdería lo mejor dibujado de los dos.

Las barras de bronce solo se notan al cruzar el río por lo más ancho (25,2 m/s con ellas y 20,8 sin ellas). Con la salida 1
tendrían sentido: poner metal donde nadie mira.

## 5. En qué orden lo haría

1. Dar formas propias a Lekal y Elariel, y el Cantón de la Inquisición. Es poco trabajo y cambia lo que se ve desde el aire.
2. Las comisarías aplacadoras: 6 u 8 para empezar.
3. El mapa azul con el peligro.
4. Un segundo golpe grande con interior. Hasting es la mejor candidata: siete torres y puentes, así que se juega en el aire.
5. Que un cambio en el plano se quede en su sitio, antes de cualquier editor.

## Fuentes

Abiertas y leídas:

- [Engadget: Arkham City, cinco veces mayor que el manicomio](https://www.engadget.com/2011/02/01/batman-arkham-city-environment-five-times-bigger-than-the-asylu/)
- [PCGamesN: una de cada cuatro casas de Unity tiene interior](https://pcgamesn.com/assassins-creed-unity/assassins-creed-unitys-paris-will-be-largest-city-series)
- [Game Informer: el mundo abierto de Mirror's Edge Catalyst](https://gameinformer.com/games/mirrors_edge_catalyst/b/playstation4/archive/2016/06/06/mirrors-edge-catalyst-game-informer-review)

Vistas solo en el resultado del buscador, sin verificar:

- [StudyCountry: tamaño de Arkham City](https://www.studycountry.com/wiki/how-big-is-arkham-city)
- [Engadget: Arkham Knight, cinco veces Arkham City](https://www.engadget.com/2014-03-05-batman-arkham-knight-set-one-year-later-five-times-larger-tha.html)
- [Twinfinite: los mapas más grandes de la generación](https://twinfinite.net/2017/04/this-console-generations-8-largest-open-world-maps/3/)
- [Twinfinite: el Manhattan de Spider-Man](https://twinfinite.net/news/heres-how-big-spider-man-ps4s-open-world-map-is-compared-to-manhattan/)
- [VideoGamer: Rocksteady y el tamaño de Arkham City](https://www.videogamer.com/news/arkham-city-structure-has-never-been-done-before/)
- [TweakTown: la regla de los 40 segundos](https://www.tweaktown.com/news/59420/witcher-3s-40-second-rule-kept-players-engaged/index.html)
- [PC Invasion: la ciudad de Thief](https://pcinvasion.com/thief-pc-review/2)
- [17th Shard: población del Imperio Final](https://www.17thshard.com/forums/topic/2771-population-of-the-final-empire/)
