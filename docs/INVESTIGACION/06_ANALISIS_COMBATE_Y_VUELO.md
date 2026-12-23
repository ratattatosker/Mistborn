# Análisis del combate, el vuelo y las misiones (2026-12-23)

Pedido por el director: «analiza el juego cómo lo jugaría una persona», con Acero y Hierro siempre a mano. Lo jugó un
robot con pulso y reflejos de persona (reacción de 0,25 s, puntería con error), sin trampas. Las cifras son de juego, no
de rendimiento.

## A qué juegos recuerda el combate

- **A puñetazos, a Batman: Arkham en versión simple.** Un botón te lleva al enemigo, R contraataca, atacan de dos en dos y
  los demás rodean. El contraataque que desarma recuerda a Assassin's Creed IV: Black Flag.
- **Con metales, en la práctica, a Super Mario.** Lo que gana es saltar y caer encima.

| Forma de pelear | Rival | Ganadas |
|---|---|---|
| Salto con moneda y F al caer, una y otra vez | Todos los grupos probados (Bruto, Matabrumas y Lanzamonedas incluidos) | 13 de 13 |
| Solo Q | 3 soldados | 6 de 6 |
| Solo Q | 2 Matabrumas y 1 Bruto | 0 de 9 |
| Solo Q | 3 soldados y 1 Lanzamonedas | 0 de 3 |
| Parado, apuntando monedas a la cabeza | 3 soldados | 1 de 6 |
| Monedas desde un tejado de 5 m | 3 soldados | Nadie le toca |
| Sin metales | 1 soldado | 8 de 8 |
| Sin metales | 2 soldados | 2 de 6 |

Conclusión: una sola respuesta sirve para todo, la moneda apuntada no compensa el riesgo de pararse y desde un tejado no
hay pelea. De ahí «siempre hago lo mismo».

## Misiones: con Acero y una moneda sobraba todo lo demás

- **El robo:** 45 segundos y ni un rasguño. Saltó la muralla con una moneda, entró por la claraboya y cogió el libro. El
  uniforme, el Latón, el Cinc, el desagüe y la puerta no hicieron falta.
- **Encargos**, con el robot colocado cerca: duelo 4 s, faroles 10, soplón 11, susto 14.

## Por qué el vuelo se sentía rígido

| Causa | Antes | Ahora |
|---|---|---|
| El alcance se cortaba en seco a 50 m | De 500 puntos de vuelo, E cogía algo en 215 | En 455 |
| E solo cogía lo que estaba casi en la mira | (incluido arriba) | Coge el metal más cercano a la mira |
| Cima de Venture: la aguja quedaba fuera de alcance por poco | Imposible desde el tejado | Dos tirones: gárgola y aguja |
| Pocos tejados con metal | 32 % | 90 % |
| Tirar de un anclaje y soltar para pasarlo acababa en choque | 1–3 de 40 pasan | 34–36 de 40, a unos 30 m/s |
| La moneda borraba la carrera | Sales siempre a 9 m/s | Conservas la que traías |
| La moneda te dejaba colgado arriba | 0,80 s casi parado | 0,23 s |

La moneda sigue siendo alta: 12 m con un toque, 16 manteniendo Espacio.

## Godot 4.8

Se pasa porque ya aporta: un 11 % menos de trabajo de procesador en la misma escena (medido en el equipo de pruebas, no en
la HD 620), `Trail3D` para la estela y el arreglo del ratón de alta frecuencia en Windows. Los rayos más rápidos y las
texturas por partes no le sirven a este juego. Notas de la versión: https://godotengine.org/releases/4.8/

## Mapa 3D

- Watch Dogs: ciudad en alambre azul y transparente, de memoria (sin verificar).
- GTA 6: webs de fans dicen que el minimapa tiene edificios en relieve. Se contradicen entre sí; sin verificar.
  https://gta6explained.com/blog/gta-6-minimap-navigation-3d-gps-design · https://gtaplaybook.com/gta6/guides/map-and-gps/
