# La cámara al volar (2026-12-30)

Director: «no se, investiga tu la mejor forma». Decidida, sin programar. Lámina: `docs/laminas/camara.jpg`.

## Respuesta corta

**La cámara respira y no gira sola mientras apuntas.** Sales disparado y ella te alcanza un instante después; nunca tapas lo
que empujas; al caer te ve desde arriba, y a ras de tejado baja contigo.

Hoy pasa lo contrario: durante el vuelo el personaje va clavado en el mismo punto de la pantalla, encima de la mira. Se empuja
la punta de una torre y lo que se ve es la espalda. Por eso el vuelo parece plano aunque la velocidad sea buena.

## Lo medido

| | Spider-Man (2018) | Mistborn hoy | Propuesta |
|---|---|---|---|
| Cuánto ocupa el personaje, en alto | 14–27 %; 8–10 % al caer; 45 % al frenar | 17–28 % | 16–23 % |
| Por dónde se mueve (0 arriba, 100 abajo) | 22–63 | 53–60 | 47–66; en los empujones llega a 32 |
| Cuánto viaja en tres segundos | unos 30 puntos | 13 | 21, y 36 en una de cada diez |
| Campo de visión vertical | — | 60–79° | 60–72° |
| Cuánto se desliza un blanco a 30 m | — | 15 grados por segundo | 15 grados por segundo |

La última fila es la que importa para apuntar: la cámara se mueve más y la mira no sufre. Catorce de esos quince grados son
del propio vuelo.

Cómo se midió: Spider-Man, a ojo sobre vídeo con una rejilla del 10 %, en 96 fotogramas de dos tramos de doce segundos.
Mistborn, con el robot en tres vuelos que cruzan la ciudad de este a oeste (97 s), con las dos cámaras mirando el mismo
vuelo. Las cifras sin aclaración van del 10 al 90 % del tiempo.

Una primera propuesta se alejaba hasta 9,5 m y se descartó: de noche, el personaje se perdía contra la ciudad.

## Las reglas

1. **Un solo engranaje.** Distancia y campo de visión se mueven juntos con la velocidad (`smoothstep` de 8 a 34 m/s): de 4,5 a
   7,2 m y de 60 a 72°. Se abre rápido (4 por segundo) y se cierra despacio (0,9). Hoy van con curvas distintas.
2. **Se queda atrás.** La cámara siente la velocidad con retraso (3,2 por segundo) y se desplaza 0,13 m por cada metro por
   segundo de diferencia, con topes: 2,4 m hacia abajo, 1,6 hacia arriba, 2,6 atrás, 0,6 adelante y 0,6 a los lados.
3. **La mira queda libre.** El hombro crece con la distancia, de 0,55 a 1,15 m: el personaje va siempre entre el 39 y el 47 %
   del ancho, a la izquierda de la mira.
4. **A ras, baja.** A menos de 7 m del suelo o del tejado y a más de 12 m/s, la cámara baja hasta 0,75 m. La velocidad se nota
   por lo que pasa cerca.
5. **Se ladea poco.** Hasta 3° en los giros, con una opción para quitarlo.
6. **No gira sola mientras usas el ratón ni mientras quemas Acero o Hierro.** Solo tras un segundo sin tocarlo, como hoy.
7. **Un golpe por aterrizaje.** Una bajada corta, sin temblor.

Lo que hoy da +8° de campo de visión al salir disparado sobra casi entero: el retraso ya cuenta el empujón. Se deja en la mitad
y se prueba.

## Lo que no se copia

- **La cámara que sigue el arco por su cuenta,** como en Spider-Man. Allí no se apunta a nada; aquí el ratón elige el metal.
- **El golpe de campo de visión en cada tirón.** Con empujones cada segundo marea.
- **El desenfoque de los bordes.** Ensucia un dibujo pintado y cuesta en la HD 620.

Al programarla cambian las reglas S-CAM-02, 03 y 04 de `docs/BIBLIA/05_CAMARA.md`. El código es `scripts/player/camera_rig.gd`.

## Fuentes

Abiertas y leídas:

- [La cámara de Spider-Man, sobre la charla de Doug Sheahan en la GDC](https://jbsiraudin.github.io/blog/spiderman-dolly)
- [Un resumen](https://matellion.blogspot.com/2016/08/50-common-game-camera-mistakes-and-how.html) y [un artículo](https://www.vice.com/en/article/lights-camera-distraction-the-problem-with-virtual-camera-systems) sobre [la charla de John Nesky](https://gdcvault.com/play/1020460/50-Camera): cincuenta errores de cámara

Vistas para medir, sin guardar nada en el repositorio:

- [Spider-Man, siete minutos de balanceo](https://archive.org/details/youtube-fkJmOUo1Z_Q)
- [Gravity Rush 2](https://archive.org/details/youtube-ZCgp9rxt8nk)

Solo en el resultado del buscador, sin verificar:

- [Popular Science: la física del balanceo](https://www.popsci.com/marvels-spider-man-ps4-playstation-swinging-physics/)
- [Red Bull: el traje aéreo de Just Cause 3](https://redbull.com/sg-en/just-cause-3-how-to-wingsuit-like-a-boss)
