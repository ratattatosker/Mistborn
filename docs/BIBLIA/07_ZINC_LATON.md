# Zinc y Latón (S-ZI / S-LA)

Pilares: P09, P12. Referencias: R27–R30.
Canon: el **Zinc aviva** (enciende) emociones; el **Latón aplaca** (apaga) emociones.
Se actúa sobre emociones que ya existen. **No hay control mental ni órdenes.**
Un buscador (Bronce) detecta su uso; un humeador (Cobre) lo oculta.

- **S-ZI-01 — Multitud como sistema (R29).** Las multitudes skaa y nobles tienen un
  estado emocional (miedo, ira, calma, curiosidad). Zinc sobre una multitud nerviosa =
  disturbio que distrae a la guardia; Latón = calma que te deja pasar entre ellos.
- **S-ZI-02 — Enemigos individuales (R27).** Avivar el miedo de un guardia asustado lo
  hace huir; avivar su ira lo hace atacar sin pensar (abre su guardia); aplacar su
  sospecha lo devuelve a la patrulla. Cada enemigo tiene una emoción dominante visible
  con Estaño fino o Bronce (lectura).
- **S-ZI-03 — Conversaciones como duelo (R28).** En diálogos clave se lee la emoción del
  interlocutor y se empuja en el momento justo; empujar mal (emoción equivocada) se
  nota y tiene consecuencias.
- **S-ZI-04 — Riesgo.** Usarlo cerca de un buscador (Inquisidor, bronce) te delata.
  Usarlo en exceso sobre la misma persona la vuelve suspicaz.
- **S-ZI-05 — Sigilo social (R30).** Paciencia y observación: Latón para pasar
  desapercibido en fiestas nobles; Zinc para crear la distracción.

## Implementado (2026-12-17)

Con el Latón o el Cinc encendidos, el guardia más cercano a la mira (hasta 25 m, dentro de un cono de 12° y a la vista) recibe un empuje continuo sobre sus emociones. El empuje se carga poco a poco y, al completarse, el guardia toma un estado con nombre que se ve sobre su cabeza como una palabra: «calma», «furia» o «miedo» (mientras se carga, la palabra aparece tenue y se va llenando). Sobre la idea de las Condiciones de Vampiro: Réquiem, cada estado dura hasta que se resuelve o se agota su tiempo, y sigue mientras se siga quemando el metal sobre él.

Fiel al canon, la Alomancia emocional no crea emociones: apaga o enciende las que ya existen. Por eso el resultado depende del ánimo del guardia:

- Latón sobre cualquier guardia: **calma** (20 s). Olvida su sospecha (la atención vuelve a cero y sigue bajando) y vuelve a su ronda. En combate cuesta mucho más y, si funciona, baja la porra y pasa a buscar, inseguro.
- Cinc sobre un guardia tranquilo (ronda o pausa): el aburrimiento se vuelve **furia** (14 s). Sale corriendo hacia el punto que tenías en la mira y lo registra: un señuelo.
- Cinc sobre un guardia inquieto (sospecha, investigación, búsqueda o combate): la inquietud se vuelve **miedo** (10 s). Huye de lo que le inquietaba unos segundos y luego se agacha, encogido.

Aplomo: cada tipo de guardia resiste distinto (soldado 0,3; ojo de estaño 0,35; matabrumas y lanzamonedas 0,5; buscador 0,6). El bruto se enfurece con facilidad (0,1) pero cuesta calmarlo (0,6). Un guardia inquieto resiste más que uno tranquilo, y uno en combate mucho más. Sobre un soldado tranquilo, el efecto tarda unos 1,6 s.

Sin avivar (regla del director). Lo que delata al alomántico es el Buscador: siente los pulsos y se vuelve hacia de dónde vienen.
