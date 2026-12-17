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

## Implementado (2026-12-17, versión canon)

La primera versión se rehízo el mismo día para acercarla a los libros (`docs/LORE`): la Alomancia emocional toca sentimientos, no mentes; puede ser un toque suave sobre un grupo o un empujón forzado que la víctima nota; y dura mientras se empuja.

**Zona y foco.** Con el Latón o el Cinc encendidos, todos los guardias a menos de 18 m reciben un empuje suave, que no notan y que se debilita con la distancia. El guardia que tienes en la mira (hasta 25 m, dentro de un cono de 12° y a la vista) recibe uno más fuerte: sobre un soldado tranquilo tarda unos 2,5 s. Si arden los dos metales, actúa solo el último que encendiste.

**Forzar.** Si además apuntas con clic derecho, el empujón sobre el guardia de la mira es forzado: tres veces más rápido, pero él lo siente, como en los libros. Se vuelve hacia de dónde vino y queda con algo de sospecha. Es la alternativa a avivar, que está prohibido.

**Qué emoción.** El Cinc no fabrica una emoción concreta: enciende la que hay.

- Latón: **calma**. Deja lo que estaba haciendo por sus dudas y vuelve a su ronda. Mientras dura, su sospecha no pasa de un «?» pequeño y anda más despacio. En combate cuesta mucho más y, si funciona, baja la porra y pasa a buscar.
- Cinc sobre un guardia tranquilo: **furia**. Sale corriendo hacia lo último que oyó (si fue hace menos de un minuto y a menos de 50 m) o, si no oyó nada, abandona su ronda hacia delante.
- Cinc sobre un guardia inquieto o en combate: **miedo**. Huye de lo que le inquietaba y luego se encoge.

**Duración.** La emoción dura mientras empujas: al parar, la presión baja y la emoción se apaga en unos segundos. Lo que queda son sus decisiones: el guardia calmado ya volvió a su ronda, el furioso ya corre hacia el ruido y el asustado ya huyó.

**Leer al guardia.** En los libros hay que leer a la persona con los ojos. Sin Estaño, solo se nota en su cuerpo: el calmado anda despacio, el furioso corre y el asustado huye y se encoge. Con el Estaño encendido (sentidos agudizados, conexión inventada para el juego) aparece además la palabra sobre su cabeza («calma», «furia», «miedo»), tenue mientras se carga.

**Aplomo.** Soldado 0,3; ojo de estaño 0,35; matabrumas y lanzamonedas 0,5; buscador 0,6. El bruto se enfurece fácil (0,1) y se calma difícil (0,6). Un guardia inquieto resiste más y uno en combate mucho más.

**Quién lo nota.** La víctima de un empujón forzado, y el Buscador, que oye todos los pulsos, suaves o forzados. La nube de cobre (2026-12-17): quien quema Cobre es inmune al Latón y al Cinc, y su nube de 12 m oculta los pulsos de quien esté dentro.
