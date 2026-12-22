# Arte conceptual de referencia (S-ART)

Fuente: `concept_art_mistborn.zip`, enviado por el director el 2026-12-08. Son 18 imágenes del proyecto de fans
«Mistborn» de **Souls & Forge** (2021, sin ánimo de lucro, © de sus autores).
Se usan **solo como referencia de dirección**: no se copian al juego ni se calcan (P12).
Las imágenes no están en el repositorio; los nombres de archivo son los del zip.

## Qué se ve

| Archivo | Contenido | Regla que sacamos |
|---|---|---|
| image04, 05, 20 | Balaustradas y azoteas de Luthadel bajo cielo rojo de ceniza; la ciudad es un bosque de agujas | S-ART-01, 02 |
| image21, 24 | Calle estrecha de noche con faroles ámbar, pasarelas entre edificios, figura con capa; callejón skaa con luz sucia | S-ART-01, 03 |
| image22 | Bocetos de ambiente: tejados al atardecer, figuras con capa en el aire | S-ART-01 |
| image23 | **Perfil de alturas de Luthadel**: casas bajas, torres cada vez más altas y Kredik Shaw como un racimo de agujas | S-ART-02 |
| image33 | **Hoja de diseño de recorrido**: tejados y balcones (verde) como puntos de llegada, callejones (naranja) como suelo, arcos rojos de salto entre ellos, farolas como objetos trepables, piezas modulares (ventanas, chimeneas) | S-ART-03 |
| image09, 25, 34, 35 | Interiores nobles: mármol, vidrieras de colores muy saturados, luz que entra en haces | S-ART-04 |
| image10, 24 | Skaa: peto, gorra, ropa gris y sucia, descalzos o con botas rotas | S-ART-05 |
| image26 | Vin: pelo corto, camisa, cinturón de tela, descalza; la capa de bruma hecha de **tiras** | S-ART-05, 06 |
| image27, 28 | Guardias y soldados: cuero y placas marrones, escudos grandes, espadas, ballesta, cascos | S-ART-05, 07 |
| image29 | Seis variantes de un mismo personaje con abrigo largo (obligadores o nobles; ojos claveteados de Inquisidor) | S-ART-05 |
| image30 (GIF) | **Descenso con moneda**: salta de una cornisa, deja caer algo recto hacia abajo, la capa se abre, frena en el aire y aterriza de pie y tranquilo | S-PE-03-B |

## Reglas

- **S-ART-00 — Pintado como Arcane (director, 2026-12-22).**
  - La pincelada, la luz y los bordes se pintan sobre cada superficie. No hay filtro de pantalla: la imagen es nítida.
  - Los volúmenes se separan con un filo de luz del color de la luz cercana, no con una línea de tinta.
  - Los efectos (humo, chispas, golpes, metal) son dibujos 2D de pocos fotogramas.
  - Suelo de 30 fps en la HD 620 y resolución siempre máxima: antes se recortan distancia y efectos.
- **S-ART-01 — Dos paletas (director, 2026-12-22).**
  - Tarde: negro, ceniza y rojo. Cae ceniza. El sol rojo está bajo: solo alumbra los pisos altos y las calles quedan en sombra.
  - Noche: blanco, negro azulado y gris oscuro. La bruma es blanca vista desde los tejados.
  - La luz cálida y pálida de faroles y ventanas marca dónde hay gente y metal.
  - De noche el cielo está cerrado; las estrellas solo se ven con Estaño.
  - La partida empieza de tarde con ceniza cayendo y anochece en unos 30 segundos, en este orden: la luz roja trepa por los muros y se va, los faroles se encienden en ola desde la Fortaleza Venture y la bruma sube desde las calles.
  - La bruma no entra bajo techo (canon). Cerca de ti lleva volutas dibujadas que se apartan a tu paso.
  - La ceniza depositada se ve siempre: montones al pie de los muros, tejados, cornisas y alféizares.
- **S-ART-02 — Perfil de alturas.**
  - La ciudad sube por escalones legibles: casas bajas, torres y Kredik Shaw.
  - Las agujas son puntos de referencia para orientarse (P06) y anclas de Acero/Hierro.
  - Desde cualquier tejado tiene que verse una aguja más alta a la que ir.
- **S-ART-03 — Diseñar por nodos.** Un bloque de ciudad se diseña como en image33:
  - puntos de llegada en tejados y balcones a alturas variadas;
  - callejones como ruta de suelo;
  - arcos de salto entre ellos que el Acero o el salto cargado cubren;
  - farolas y chimeneas como anclas o asideros;
  - piezas modulares (ventanas, chimeneas, balcones) para variar sin modelar cada casa.
- **S-ART-04 — Las vidrieras son luz de juego.**
  - En interiores nobles, una vidriera iluminada es la fuente natural del deslumbramiento del Estaño (S-ES-03).
  - Mismo sistema que el farol: deslumbra a quien aviva y la mira de frente.
- **S-ART-05 — Cada rol se lee por la silueta, no por el color.**
  - Skaa: peto y gorra.
  - Guardia: escudo, casco, peso. Guarnición con peto, casco y capa negra; guardia de una Casa con sus colores y sin capa (director, 2026-12-22).
  - Enemigos con poderes: camuflados entre los demás. Un solo detalle (bolsa, pañuelo, colgante o nudillos vendados) y la armadura forrada de cuero; los soldados corrientes llevan esas mismas cosas por turnos, así que es una pista y nunca una prueba. Lo que delata es el Bronce y las líneas azules.
  - Noble u obligador: abrigo largo hasta el suelo.
  - Vin: pequeña, con la capa en tiras.
  - En la bruma el color se pierde, la silueta no. Además, las siluetas del Estaño son todas de un mismo azul (#008CFF).
- **S-ART-06 — Capa de bruma (repuesta el 2026-12-22; se queda como parte del protagonista original).** Hombros cerrados y 55 tiras en dos capas que cuelgan de 14 cadenas simuladas (`player/mist_cloak.gd`), sobre la capucha y la ropa pintadas del protagonista. Al caer se abren como un paraguas. Solo visual. Corrige lo que motivó retirarla: las tiras se curvan, cuelgan rectas en reposo, siguen la columna y se apoyan en brazos, torso y piernas.
- **Retirada anterior (2026-12-09).** Se eliminó la capa procedural de Pass 23 (`mistcloak_cape.gd`) y las tiras de la figura de reserva. Motivo, según la revisión con capturas: 11 tiras rígidas que no se curvaban, pasaban de la horizontal (hasta ~110°), no reaccionaban al andar hacia atrás, no seguían la columna y atravesaban las piernas.
- **S-ART-07 — El metal se ve.** Cascos, hebillas, escudos con remaches y espadas son lo que el jugador empujará y tirará (S-AC-07), así que deben brillar y leerse a distancia.

## Decisiones del director (2026-12-08)
- **Modelos (sustituido el 2026-12-22):** todos usan el esqueleto y las animaciones de `character.glb`, y encima una malla pintada propia (`characters/character_looks.gd`, hecha con `tools/personajes/`). El antiguo **filtro de color** (`apply_tint`, `NPC_TINTS`) queda de reserva por si se instala un `character.glb` con otro esqueleto.
- **Aterrizaje con moneda:** adoptado (S-PE-03), pero **la moneda solo sale con Espacio×2**, nunca con una pulsación.
- **La capa de bruma es solo visual** (también en el GIF): el freno de capa con Z se retiró. Agacharse va en C.
- **Saltos pequeños:** image33 no pide un recorrido rápido por tejados. Pide que, si quieres, puedas ir de tejado en tejado a saltitos sin metales, porque todos los metales se agotan. Hecho: ver S-ART-09.

### S-ART-09 — Saltos pequeños sin metales (hecho)
- Dentro de una hilera, dos casas vecinas difieren como mucho en una planta y comparten el tipo de tejado.
- Si el escalón entre sus tejados supera 2,3 m, el tejado bajo lleva una chimenea medianera que lo parte en dos saltos (salto normal 1,26 m + agarre 1,6 m = 2,86 m).
- Medido en la ciudad: 1 583 uniones, 1 138 con chimenea, escalón máximo 2,1 m. Un bot sin ningún metal sube y baja 8 uniones (las más altas y una muestra) sin daño.
- De paso se corrigieron tres fallos de colisión de los tejados a dos aguas que impedían andar por ellos (ver `docs/PASS_25_CONTROLES_NPC_TEJADOS.md`).

## Propuestas originales (2026-12-08, ya decididas arriba)

### S-ART-08 — Un solo modelo para todos los personajes (provisional)
- **Sí**, con una condición: el mismo esqueleto y la misma malla base, pero cada rol lleva **1–2 piezas de silueta** encima (casco y escudo, abrigo largo, gorra y peto) y una paleta propia.
- Ventajas:
  - las animaciones (UAL1) sirven para todos;
  - una sola importación;
  - cambiar de modelo más adelante no toca la lógica.
- Riesgo si solo se recolorea: de noche, en la bruma y con siluetas azules del Estaño, no se distingue a un guardia de un noble. Eso rompe el sigilo (Pass 21) y la lectura de quién lleva metal (S-AC-07).
- ~~El jugador conserva la capa de bruma, para no confundirlo nunca con un NPC.~~ La capa se quitó el 2026-12-09. Desde el 2026-12-22 la capa y la capucha vuelven a distinguirlo.

### S-PE-03-B — Aterrizaje con moneda («parry a la caída»)
- Es la alternativa a la Z con Peltre de Pass 24. Coincide con el GIF image30 y con el canon (Vin frena caídas empujando monedas).
- **Propuesta:** Espacio pulsado en los últimos ~0,3 s antes del impacto suelta una moneda bajo los pies y da un empujón seco.
  - Anula la velocidad de caída, con pausa de impacto, clang y polvo.
  - Aterrizas de pie, sin daño y sin coste de Peltre.
  - Gasta una moneda; sin monedas, no hay parry.
- Encaja con lo que ya hay:
  - Espacio mantenido en el aire ya es «Empujar abajo» (Pass 23): frena de forma continua, pero imprecisa y costosa;
  - el toque a tiempo es la versión perfecta del mismo verbo;
  - el círculo de tiempo de Pass 24 sirve tal cual.
- Qué pasa con el Peltre: deja de necesitar la Z y vuelve a ser pasivo (absorbe daño si fallas el parry). Además se queda el salto cargado.
- La Z queda solo para agacharse (la capa ya no existe). Desaparece el conflicto entre tocar y mantener la Z.
- Riesgo (comprobado en el código, `_update_jump_bible`): hoy una pulsación de Espacio en el aire hace dos cosas según la distancia al suelo.
  - Más de 2,6 m: empieza «Empujar abajo».
  - Menos: es un salto guardado para cuando toques suelo.
  - A 15–20 m/s, 0,3 s antes del impacto son 4,5–6 m, dentro de la zona de «Empujar abajo».
  - Regla: si el aterrizaje dolería (el anillo no está en blanco) y faltan ≤ 0,3 s, la pulsación es parry. Si no, se queda como hoy.
  - En caídas seguras no cambia nada.
