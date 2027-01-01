# Plan: el juego grande

> **Desde el 2027-01-01 manda `docs/LO_QUE_HAY_Y_LO_QUE_FALTA.md`** (192 respuestas del director). Lo de abajo sirve de detalle y de historia.

**Aprobado por el director el 2026-12-30, sin tope de peso. Cada cosa se le pregunta otra vez antes de integrarla.**

Un mundo abierto con campaña, al estilo de Assassin's Creed, GTA y Watch Dogs, de 20 a 30 horas. Primero todo lo jugable y, al
final, un banco de misiones para montar la historia encima. Lo decidido está en `INVESTIGACION/00_DECISIONES.md` («Diez rondas»)
y las láminas, en `laminas/` (el plan entero, en `laminas/plan.jpg`).

## De un vistazo

**Orden cambiado por el director el 2026-12-30:** «lo que nos permita hacer mejores fotos promocionales va primero». El contenido
aprobado es el mismo; cambia cuándo llega cada cosa. `laminas/plan.jpg` enseña el orden anterior.

| | Bloque | Lo que da |
|---|---|---|
| 1 ✔ | Pelea y vuelo | Foto: tú en el aire con la capa abierta, y un golpe de dagas |
| 2 ✔ | Luz y calle | Foto: la calle de noche sin paredes negras, con telas, humo y charcos |
| 3 ✔ | La ciudad gótica, por fuera | Foto: Kredik Shaw como catedral negra y las fortalezas sobre la bruma |
| 4 ✔ | El salón de Elariel | Foto: un interior noble bajo un techo de vidrieras |
| ★ 1 ✔ | El aspecto nuevo | Piedra real, tinta y luz a pinceladas en toda la ciudad; suelos, plazas y calles llenas |
| ★ 2 ✔ | El día y su gente | Un día entero con cien personas, cuadrillas que barren la ceniza y corrillos donde esconderse |
| 5 | Lo que se nota y no se ve | Que todo conteste a pie, el sigilo que se oye, la interfaz y la música al volar |
| 6 | Luthadel, el doble de larga | Cruzar 3,6 km de ciudad sin esperas |
| 7 | La ciudad viva | Pasar un día entero: disfrazarte, seguir a alguien, conducir un carruaje |
| 8 | Puertas adentro | Vivir en el taller de Clubs, comprar, robar tiendas y colarte en 300 casas |
| 9 | Lo de abajo y las primeras fortalezas | Bajar a la ciudad enterrada y entrar en otras tres fortalezas |
| 10 | Te buscan | Huir del Inquisidor y engañar a una ciudad que aprende de ti |
| 11 | Las demás fortalezas y tu crecimiento | Las otras ocho, los cantones y Kredik Shaw por dentro, y tu propio nacido de la bruma |
| 12 | El banco de misiones | Todo lo jugable está montado: empieza la historia |
| ◌ | **Optimizarlo todo** | Pendiente, sin fecha: que el juego cargue antes, vaya más suelto y tenga un código más limpio |
| | La campaña | De 20 a 30 horas, con su tanda de preguntas propia |

**Los dos bloques con estrella** los decidió el director el 2026-12-31 y van antes que nada (`INVESTIGACION/00_DECISIONES.md`, «El aspecto
nuevo»). Sustituyen a la sesión de fotos.

**Por qué en este orden.** Primero lo que se ve en una imagen quieta. La ciudad se parte en dos: las fachadas se rehacen al tamaño
de hoy, porque las piezas sirven igual cuando crezca, y el doble de largo espera, porque exige cargarla por trozos y en una foto
no se nota. Elariel se adelanta sola por ser el salón más pequeño y el más vistoso. Detrás de las fotos, el orden de antes.

## Orden desde el 2027-01-01: de lo que menos gasta a lo que más

Lo pidió el director: «desde lo que menos tokens gasta a lo que más». Lo que depende de otra cosa va detrás de ella. Cada punto se
pregunta antes de meterlo; los números de bloque son los de abajo.

1. Limpieza, volumen y F9. Hecho el 2027-01-01.
2. El mercado, con más puestos llenos. Hecho el 2027-01-01.
3. Pasos distintos en cada suelo. Hecho el 2027-01-01.
4. Fallos que se ven en las fotos. Hecho el 2027-01-01, menos el pantalón del guardia (los personajes no se tocan).
5. Lecciones de tutorial: pelea, Latón y Cinc, encargos y pasar el tiempo. Hecho el 2027-01-01.
6. Guardias que rodean las manzanas al perseguirte.
7. Viaje rápido.
8. Coleccionables, porcentajes y logros.
9. Mando.
10. Partir `guard.gd`.
11. Bloque 5, con una música sencilla hecha por código.
12. Optimizarlo todo.
13. Perros, ballesteros y bandas.
14. Bloque 6, la ciudad el doble de larga.
15. Bloque 10, te buscan.
16. Bloque 7, la ciudad viva.
17. Bloque 12, el banco de misiones.
18. Bloque 9, lo de abajo.
19. Bloque 8, puertas adentro.
20. Bloque 11, las demás fortalezas y tu crecimiento.
21. Fellise y Fadrex.
22. La campaña.

## 1. Pelea y vuelo

- **Cuerpos** nuevos, cada clase con su andar. Hecho; no se les dedica más tiempo.
- **Pelea.** Hecho: 6 o 7 golpes por soldado, barra de aturdido, papeles en grupo, la Q que da a quien miras. El 2027-01-01 la
  sustituyó entera la pelea nueva, con parada, equilibrio, remates y metales físicos (`BIBLIA/12_COMBATE.md`).
- **Brilla el metal** en vez de dibujarse las siluetas azules.
- **Vuelo.** El cuerpo cambia con la velocidad y con lo bien que encadenas, la capa larga obedece al aire, y la cámara respira
  (`INVESTIGACION/09_CAMARA_DE_VUELO.md`). Anillo de ceniza, tu hueco en la bruma y trazos de viento.

*Listo cuando* el robot tarde de 5 a 8 segundos con un soldado y una captura en pleno vuelo se sostenga sola.

## 2. Luz y calle

- **Plantas bajas** que se lean de noche: hoy son paredes negras.
- **El fuego de los braseros,** que hoy es una bola naranja.
- **Telas, faroles y humo** que se mueven a tu paso; huellas, charcos y cosas que se rompen.

## 3. La ciudad gótica, por fuera

- Al tamaño de hoy. Edificios siempre rectos: Arcane es luz, color y pincelada.
- **Kredik Shaw** como catedral negra.
- **Cada clase, su casa.** Skaa negra y remendada, mercader, noble impecable. Los mil años encima.
- **Las ocho fortalezas de hoy,** ninguna igual: Lekal en pirámide, Hasting con sus puentes en el aire.

## 4. El salón de Elariel

- Un salón de una planta bajo un techo de vidrieras, según los libros. Hecho, con sus cuatro entradas.

## ★ El aspecto nuevo y el día

- **1, hecha el 2026-12-31.** Cada barrio con su pared, su tejado y su suelo; tinta fuerte; sombras del sol y de los faroles; las
  plazas con su símbolo, Cuatropozos, el Channerel negro, las calles con cosas, los tajos a tinta y la capa sin pinchos. Lámina:
  `laminas/antes_ahora.jpg`.
- **2, hecha el 2026-12-31.** El tiempo corre: alba, día, anochecer y noche. Hasta cien personas en corrillos donde esconderse,
  mercado, comedores, mendigos, cuadrillas que barren la ceniza, carros y carruajes. La capa se pone y se quita en la segunda página
  de la rueda. Falta medirlo en el portátil del director. Lámina: `laminas/dia_y_gente.jpg`.
- Las fotos promocionales salen de las láminas de cada entrega. `HOJA_DE_RUTA_FOTOS.md` está aparcada.

## 5. Lo que se nota y no se ve

- **Sensación de juego a pie.** Peso según el Peltre; andar, saltar, caer y la guardia contestan; cada metal, su nota y su símbolo.
- **Sigilo que se oye:** el mundo se calla y una cuerda se tensa. Arco nuevo.
- **Interfaz «Viva, a pincel»:** sale lo que usas y se deshace en ceniza.
- **La música sube** al encadenar en el aire.

## 6. Luthadel, el doble de larga

- **La ciudad se carga por trozos.** Es lo primero: cargarla entera, con cuatro veces más casas, tarda 21 segundos y pide 1,7 GB.
- **El plano, el doble de largo,** 3,6 km, sin perder las calles, las puertas ni el río del mapa oficial. Más hondo: patios,
  pasajes y pisos altos.
- **Las cuatro fortalezas que faltan** por fuera (Erikell, Haught, Izenry y Geffenry) y el Cantón de la Inquisición.
- **Tejados** que suenan distinto y el camino de los barrenderos.
- Todo lo que ya se juega, recolocado: robo, encargos, refugios, tutorial, minimapa y hoja de tinta.

*Lista cuando* vaya a 30 imágenes por segundo estables en tu portátil y se cruce volando sin esperas.

## 7. La ciudad viva

- **El reloj:** noche 35 minutos, alba 3, día 18, anochecer 4. Ningún encargo cambia la hora: te sientas y la eliges tú.
- **Gente con horario:** talleres por la mañana, nobles por la tarde, tiendas de día y de noche.
- **Hacer vida:** vestirte de skaa, criado, guardia o noble y moverte como quien dices ser; seguir, escuchar y robar del bolsillo.
- **Latón y Cinc en la calle,** no solo con los guardias.
- **Carruajes:** conducir, colarte, caer encima, perseguir y pasear.
- **Una canción de muchas pistas** que suben y bajan según lo que pasa.
- *A los mapas:* la esfera de las horas y las paradas de carruajes.

## 8. Puertas adentro

- **El taller de Clubs,** tu casa: plano, frascos, disfraces, cama, desván para entrenar y tres salidas. Al morir vuelves ahí.
  Propuesta: las otras once hogueras de hoy se quedan como escondites pequeños, para dormir y curarte.
- **El dinero:** las monedas que lanzas son las que gastas.
- **40 tiendas y tabernas, 60 talleres y 200 casas,** cada una con algo dentro.
- **Sigilo de interior:** apagar la luz, esconderte, encontrar lo oculto con el metal. Es el terreno del Estaño.
- *A los mapas:* las casas con luz y los rumores.

## 9. Lo de abajo y las primeras fortalezas

- **La ciudad enterrada,** las guaridas de bandas y los pasadizos de los nobles.
- **Tres fortalezas por dentro:** Venture rehecha según los libros, Hasting y Lekal.
- *A los mapas:* el azul entero, planta a planta (`INVESTIGACION/08_DOS_MAPAS.md`).

## 10. Te buscan

- **La ciudad aprende:** pone rejas donde entras, deja el metal si abusas del Acero, cuenta cómo eres. Y se la engaña.
- **El Inquisidor.** Uno, que oye arder tus metales. El Bronce te avisa y el Cobre te ayuda.
- **Nobles que se baten.**
- *A los mapas:* la mancha roja, tu rastro y las rejas nuevas.

## 11. Las demás fortalezas y tu crecimiento

- Las otras ocho fortalezas, los cuatro cantones, la Guarnición y Kredik Shaw por dentro.
- El árbol de habilidades, ya decidido en diciembre: una rama por pareja de metales, y no caben todas en una partida.
- Un repaso a los ocho metales, para que ninguno se quede en el frasco.

## 12. El banco de misiones

- Una misión se monta con piezas: ir, seguir, robar, escapar, escuchar, convencer, sabotear. Pone su hora, su ropa y su tiempo.
- Diálogos escritos y escenas con el propio juego, sin voces grabadas.
- La prueba será rehacer el robo de Venture con el banco, sin inventar una misión nueva.

## ◌ Pendiente, sin fecha: optimizarlo todo

Pedido por el director el 2026-12-31: «optimizar el juego al máximo. incluyendo código y todo lo posible en todo el juego».

- **La carga.** Levantar la ciudad tarda de 6 a 7,5 segundos en el equipo de pruebas. El límite de la prueba subió de 6 a 8 hasta que
  se haga esto; después, vuelve a bajar.
- **Imágenes por segundo,** memoria y peso de la descarga. Se mide antes de tocar: hace falta el informe de F9.
- **El código:** lo repetido, lo que ya no se usa y los ficheros demasiado grandes (`guard.gd` pasa de 4000 líneas).

## Después: la campaña

La historia, contigo. Cuenta aproximada: con misiones de media hora, 20 o 30 horas son de 40 a 60 misiones. Por eso el banco va
antes.

## Lo que puede torcerse

- **Tu portátil.** Yo solo mido por comparación, sin tarjeta gráfica. Hace falta tu informe de F9 en la sesión de fotos y al acabar los bloques 6 y 7.
- **Los cuerpos nuevos.** Salen de la misma colección que tu personaje, así que el esqueleto debería servir. La ropa está sin
  comprobar y es lo primero que se prueba; si no encaja, se arreglan los cuerpos de hoy y te lo digo.
- **Las fortalezas.** Con los cantones, la Guarnición y Kredik Shaw son dieciocho interiores a mano. Es lo que más trabajo da de
  todo el plan.
- **La descarga.** El juego pesa 25 MB, y en diciembre se acordó no pasar de 20. Los cuerpos nuevos ocuparán el sitio de los de
  hoy (11 MB), pero la ciudad, la música y el andar grabado suman. Tope propuesto: 40.
- **La música y las caras.** Puedo componer algo sencillo con sonidos hechos por código. Una orquesta o primeros planos como los
  de Arcane, no.

## Fuera del plan hasta que lo digas

Perros, ballesteros y bandas rivales; el viaje rápido (no lo elegiste el 23 de diciembre; el carruaje ocupa su sitio);
coleccionables, porcentajes y logros; mando; Fellise y Fadrex; y que volar de día tenga consecuencias.
