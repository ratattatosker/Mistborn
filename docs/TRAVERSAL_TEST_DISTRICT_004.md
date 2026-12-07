# Traversal Test District 004

## Propósito

Crear un recorrido lo bastante largo y variado como para probar el sistema de movimiento ya implementado, sin sustituir ni reescribir el personaje. La escena `traversal_test.tscn` instancia `main.tscn`, por lo que utiliza el mismo controlador, cámara y sistemas de Steel/Iron que Luthadel.

## Escala

- Terreno continuo: 1.260 × 880 m.
- Ruta principal cerrada: 4.850,16 m medidos sumando los segmentos de control.
- 22 puntos espaciados a lo largo de la ruta; comprobados individualmente mediante raycast vertical.
- Cuadrícula transversal: cinco calles de oeste a este y cuatro calles norte-sur, además de las avenidas del anillo.
- Aparición: calle original, `(0, 0.42, 13)`.

## Espacios y oportunidades de movimiento

1. **Calle de Luthadel:** inicio con escala urbana y fachadas conocidas, para comparar movimiento en calle estrecha.
2. **Avenidas de los distritos:** edificios de 3–5 plantas agrupados en filas, patios y calles transversales; permiten carrera, giros, salto de huecos y acceso a cubiertas.
3. **Ribera del Channerel:** cauce, muros, paseos, escaleras y dos puentes.
4. **Andamios y tejados:** seis redes elevadas; cuatro pasarelas por red, con rampas, plataformas y anclajes.
5. **Fundiciones:** naves industriales y cuatro grúas con pasarelas superiores y peldaños de mantenimiento.
6. **Muralla oriental:** puerta, paseo superior, torres, rampa y escalera de servicio.
7. **Patios de parkour:** cinco alturas de obstáculo, tres paredes escalonadas y un mástil metálico por patio.

## Geometría y colisiones

La masa de los edificios simplificados y sus cubiertas tienen colisiones separadas. Los tejados inclinados colocan la superficie de prueba a una altura coherente con la cubierta visible. Las piezas visuales repetidas se agrupan por material con `MultiMesh`; los edificios de referencia mantienen el generador arquitectónico compartido con Luthadel.

El marcador `TRAVERSAL_TEST_RUNTIME_OK` se emite después de comprobar que los 22 puntos de ruta tienen un collider bajo ellos. El conteo runtime de esta compilación fue 318 edificios, 24 pasarelas y 1.869 nodos `CollisionShape3D` pertenecientes al distrito.

## Tiempos teóricos

| Velocidad usada | Tiempo para 4.850,16 m |
|---|---:|
| 4,6 m/s (caminar) | 17 min 34 s |
| 7,4 m/s (sprint) | 10 min 55 s |
| 34 m/s (límite alomántico de referencia) | 2 min 23 s |

Son divisiones longitud/velocidad y no mediciones de una partida. No incluyen aceleración, frenado, colisiones, saltos, ascensos ni desvíos.

## Alcance pendiente

La validación actual comprueba que la escena se construye y que las superficies de los puntos de ruta existen. Aún hay que jugar el circuito y comprobar manualmente que cada rampa, escalera, techo y anclaje responde de manera satisfactoria; las pruebas automáticas no simulan una partida completa. Tampoco se ha medido en la Intel HD 620 objetivo.
