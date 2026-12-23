# Encargos (S-JU)

Pilares: P06, P10. Director 2026-12-23: «falta un porqué».

- **S-JU-01 — Encargos cortos en cadena.** Empiezan al terminar el robo, o en cualquier refugio: G para descansar y 8
  para pedirlos (8 otra vez los deja y devuelve el robo, que mientras tanto espera). Cada uno dura entre 20 segundos y un
  par de minutos y pide un metal distinto:

| Encargo | Qué pide | Se cumple | Se falla |
|---|---|---|---|
| Lleva el mensaje | Acero y Hierro | Llegar a un tejado a 190–270 m a tiempo | Se acaba el reloj |
| Apaga los faroles | Monedas | Cuatro apagados a la vez; un guardia los vuelve a encender | — |
| Llévate la nómina | Hierro | Tirar de la caja y alejarse 60 m | — |
| Haz que hable | Latón | 5 s a menos de 4 m de un guardia calmado (o rendido) | Queda sin sentido |
| Que te teman | Miedo, o Cinc | Que uno de los tres huya | No queda nadie en pie |
| Te han encontrado | Acero | Tumbar al Lanzamonedas | — |

- **Nada está puesto a mano.** Cada encargo se coloca en los tejados y faroles de la ciudad, a unos segundos de donde
  estás, lejos de la Fortaleza, de los refugios y de otras patrullas. Dos partidas no se repiten.
- **Racha.** Cada encargo cumplido repone los metales, cura el 25 % de la vida y alarga la racha. Morir, llegar tarde o
  estropearlo la acaba, pero nunca los encargos: vuelve el mismo en otro sitio. Se guarda la mejor racha.
- **Reloj del mensaje:** 5 s más la distancia a 10 m/s; empieza al moverte. Corriendo no se llega: hay que rebotar.
- **Más difícil cada vuelta.** Tras los seis vuelven a empezar con un guardia más (hasta dos) y un reloj un 15 % más corto.
- La nómina y la ronda son zona prohibida (rayada en el plano): dentro, los guardias te dan el alto.
- Código: `scripts/mission/night_jobs.gd`; prueba: `tests/jobs_playtest`.
