# Frascos, duración de cada metal y curación con Peltre (2026-12-10)

Encargo del director (2026-12-10): investigar cuántos frascos llevaba un nacido de la bruma y cuánto dura cada
metal según el canon; equilibrar los números («4 frascos en total es DEMASIADO poco»; «había nacidos de la bruma
con frascos de todos los metales»); los frascos llenan la barra al máximo; la curación natural gasta Peltre en
proporción, sin que se rompa.

Fuentes: dos investigaciones en paralelo (canon; juegos de referencia). coppermind.net, wob.coppermind.net,
17thshard.com y tvtropes devolvieron 403: lo que depende de ellas queda **sin verificar**.

## 1. Canon

### Cuántos frascos y por qué pocos
- **Verificado.** Anotación de *El Pozo de la Ascensión*, cap. 8
  (https://brandonsanderson.com/annotation-mistborn-2-chapter-eight/): se toma poco metal porque «it's poisonous»,
  y los copos en un frasco «make a terrible Anchor… if you're caught wearing your vials, you aren't giving much of
  an advantage to your enemies».
- **No hay ninguna cifra de frascos** en el texto leído. La estimación de fans (unos 3 por pelea) es de un foro
  bloqueado (403): **sin verificar**, y no es canon.
- **Verificado.** El atium se lo lleva OreSeur para que no se lo arranquen en combate (*El Pozo*, cap. 2).
- **Sin verificar (de memoria).** Vin lleva los frascos en el fajín o en las mangas.

### Contenido
- **Verificado.** *El Imperio Final*, cap. 3: «The vial is filled with an alcohol solution and some flakes of
  metal» — y ese frasco lleva **dos** de los ocho metales básicos mezclados.
- **Verificado.** *El Héroe de las Eras*, cap. 3: Vin bebe un frasco a mitad de combate; Elend se había tragado el
  metal antes de la batalla.
- **De memoria.** Los frascos de la banda llevan los ocho básicos mezclados; también hay frascos de un solo metal.
  La petición del director («frascos con todos los metales») encaja con el frasco de mezcla.

### Duración relativa (sin cifras en el canon)
- **Verificado.** Estaño, Peltre y Cobre se dejan encendidos casi siempre (*El Pozo*, cap. 1); el Cobre «at all
  times» (cap. 2). El atium dura segundos (cap. 2). El duraluminio gasta el otro metal de golpe (*El Héroe*, cap. 3).
- **Sin verificar (resúmenes del buscador de Coppermind/Arcanum, 403):** el Peltre es «the fastest-burning of the
  eight basic metals»; el que más dura es el Cobre y el Estaño va segundo.
- **No hay ninguna WoB con «un frasco dura X».** Las cifras del juego de rol (no canon) solo sirven de referencia.

Orden que adopta el juego: Cobre > Estaño > Bronce > Hierro/Acero/Zinc/Latón > Peltre (> oro > atium).

## 2. Juegos de referencia

| Juego | Curación | Recarga |
|---|---|---|
| Dark Souls 1 | Estus 5 → 20 (verificado) | Hoguera |
| Elden Ring | 4 → 14 frascos, reparto vida/FP elegido en la Gracia (verificado) | Gracia |
| Bloodborne | 20 viales en mano (verificado) | Desde el almacén |
| Sekiro | Calabaza 1 → 10 (verificado) | Ídolo |
| Ghost of Tsushima | Curar gasta Determinación, que no se regenera sola (verificado) | — |
| Deus Ex HR | Solo regenera la primera celda (verificado) | — |
| Dishonored 1/2 | Elixires; tope sin verificar | — |

Reglas que salen de ahí para «curar gasta Peltre»:
1. Retardo tras recibir daño (DXHR, Halo): no se cura en mitad del combate.
2. Tramo gratis con tope y tramo de pago (primera celda de DXHR; Bycer 2011, Game Developer): sin espiral de muerte.
3. Coste fijo por punto de vida y visible antes de gastarse (Cooney sobre DXHR: no ocultar el coste).
4. Con el Peltre a 0 la curación se para en el tope gratis, no en 0.
5. Sin trampa de esperar quieto: el Peltre no se regenera solo; sale de frascos y del botín (Ghost of Tsushima).

## 3. Números adoptados (iniciales)

**Duraciones (u/s encendido; barra de 100 u):**

| Metal | Antes | Ahora | Barra llena |
|---|---|---|---|
| Peltre | 0,3 | 0,4 (+0,5 al correr; curar aparte) | ≈ 4 min |
| Estaño | 0,4 | 0,12 | ≈ 14 min |
| Cobre (sin implementar) | 0,5 | 0,08 | ≈ 21 min |
| Bronce (sin implementar) | 0,5 | 0,15 | ≈ 11 min |
| Zinc / Latón (sin implementar) | 0,8 | 0,25 | ≈ 7 min |
| Acero / Hierro | infinitos | **sin cambiar todavía** | — |

Acero y Hierro siguen infinitos en el código: hacerlos finitos (0,2 u/s encendidos, 1,0 u/s usándolos, 0,5 u
por pulsación, según `02_HIERRO.md`) toca toda la travesía y va en un paso propio.

**Frascos:**
- Bolsa de **10** cargas al empezar, máximo **20** (Elden Ring 4 → 14, Dark Souls 5 → 20, Bloodborne 20).
- 3 ranuras: **Peltre** (fija), **Mezcla** (todos los metales salvo el Peltre) y una a elegir (Estaño por defecto).
- Reparto en el refugio: Peltre 40 % redondeado arriba, el resto alterna → 10 = Peltre 4, Mezcla 3, Estaño 3.
- **Todo frasco llena su barra al máximo.** El de Peltre además cura el 40 % de la vida.
- Duración por refugio: 4 frascos de Peltre ≈ 16 min más de Peltre; 6 de Estaño o Mezcla ≈ 84 min de Estaño.

**Curación natural (sustituye a «el Peltre no cura»):**
- Hasta el 30 % de la vida: gratis, 1,5 de vida/s tras 6 s sin daño, con o sin Peltre.
- Por encima del 30 %: solo con el Peltre encendido y con Peltre en la barra; 2 de vida/s tras 5 s sin daño;
  cuesta 0,5 u de Peltre por punto de vida. Curar del 30 % al 100 % cuesta 35 u y tarda 35 s.
- Con el Peltre apagado o vacío: se para en el 30 %.
- «Al límite» (golpe letal con Peltre encendido) no cura: de ahí sales con el frasco de Peltre.
- La barra de Peltre muestra en rojo tenue lo que costará curarse del todo.

## 4. Sin verificar / pendiente
- Ninguna cifra canónica de frascos ni de duración: los números son de diseño, ordenados según el canon.
- El Peltre como el metal básico que más rápido arde, y el Cobre como el que más dura: solo resúmenes (403).
- Acero y Hierro finitos: pendiente.
- Con Mezcla en una ranura, el frasco de un solo metal (Estaño) hace menos; sirve cuando haya más metales.
- Nada de esto se ha jugado.
