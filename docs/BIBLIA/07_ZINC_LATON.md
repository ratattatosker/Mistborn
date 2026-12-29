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

## Cómo funciona (2026-12-23)

Sustituye a la versión del 17 de diciembre. Se retiran el empuje de zona, el empujón forzado, la furia y la palabra sobre la cabeza del guardia.

- **S-ZI-06 — Cuatro empujones (director 2026-12-18 y 2026-12-23).** La rueda del ratón cambia de pareja: Acero y Hierro, o Latón y Cinc. Con Latón y Cinc a mano, apuntando (clic derecho) a un guardia a la vista y a menos de 25 m, 1–4 le empujan un sentimiento. Se paga al empezar. El empujón entra poco a poco, como en los libros: 1,9 s con un soldado tranquilo, 3,1 s con uno que pelea. Se pierde si dejas de mirarlo 0,8 s; un compañero que se cruza no lo corta, una pared sí.

  | Tecla | Acción | Precio | Guardia tranquilo o inquieto | Guardia que pelea |
  |---|---|---|---|---|
  | 1 | Calmar | 8 de latón | Olvida sus dudas. Durante 20 s te deja pasar a su lado si andas; si corres, despierta | Te pierde de vista y te busca |
  | 2 | Intrigar | 8 de cinc | Va a mirar lo último que oyó; si fue una moneda, corriendo; si no oyó nada, unos pasos adelante | Mira atrás un instante |
  | 3 | Asustar | 12 de cinc | Según su valor: grita, huye o se esconde | Igual |
  | 4 | Desanimar | 15 de latón | Duda en atacarte | Deja de pegar; si ya está roto, se rinde |

  Bajo cada acción se lee qué hará ese guardia **antes** de pagar. Se llama a un sentimiento, nunca a una orden: el mismo empujón hace cosas distintas en un valiente y en un cobarde. El Buscador oye cada empujón, salvo que quemes Cobre.
- **S-ZI-07 — El miedo se contagia (director 2026-12-23).** Un guardia teme lo que no se explica: un compañero que cae sin que nadie vea quién fue, un cuerpo, una porra arrancada desde la bruma, tu Cinc. El miedo pasa a los que están a menos de 9 m y se gasta en una pelea cara a cara, porque un fantasma asusta más que un hombre. Tres pasos: **inquieto** (susurra y se para a mirar atrás), **apiñado** (deja su puesto, busca a un compañero y pega golpes al aire a cualquier ruido) y **roto** (huye y no vuelve esa noche). Un Aplacador a menos de 18 m borra ese miedo. El Matabrumas y el Bruto se asustan la mitad o menos.

**Aplomo** (cuánto tarda el empujón). Soldado 0,3; ojo de estaño 0,35; matabrumas y lanzamonedas 0,5; buscador 0,6. El bruto se enfurece fácil y se calma difícil (0,6). Un guardia inquieto resiste más y uno en combate, mucho más. Quien quema Cobre es inmune.

- **S-ZI-08 — Uno abre la puerta al otro (director 2026-12-25).** Cuando un empujón cala, el metal contrario queda a punto 4 s sobre **ese** guardia: entra gratis, al instante y más hondo. Sobre otro, o con el mismo metal, cuesta y tarda lo de siempre, y el segundo empujón no abre un tercero.
  - Asustar y luego desanimar: se rinde, aunque no estuviera roto.
  - Desanimar y luego asustar: huye o se esconde donde antes gritaba.
  - Intrigar y luego calmar: olvida lo que oyó. En plena pelea, calmar o intrigar lo sacan de ella.
- **S-BR-01 — Cobre o Bronce (director 2026-12-25).** No arden a la vez: el Cobre te esconde y el Bronce escucha.
  - Oír a un Buscador con Bronce deja a punto el Cobre. Si lo enciendes, te pierde: deja de ir hacia ti.
  - Cuando un Buscador se topa con tu nube, queda a punto el Bronce. Si lo enciendes, oyes de golpe a todos los que queman algo a menos de 120 m, con su color y su nombre.

Código: `metals/emotion_controller.gd` (empujar), `outlook` y `take_emotion` en `ai/guard.gd` (qué hace con ello), `ai/dread.gd` (miedo), `ui/pair_hud.gd` (la lista en pantalla).
