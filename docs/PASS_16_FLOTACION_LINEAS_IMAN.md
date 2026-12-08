# Pass 16 — Flotación, varias líneas, imán de objetivo y Visión a través de paredes

Construido sobre Pass 15. **No se ha ejecutado Godot al preparar esta pasada**: abre el proyecto,
mira la consola y prueba la lista del final antes de seguir apilando cambios.

## Qué cambia para el jugador

| Qué | Cómo se usa | Dónde se ajusta |
|---|---|---|
| Imán de objetivo | Q/E eligen el metal más cercano al centro dentro de un área amplia. Si apuntas justo a uno, ese gana siempre. El marcado no salta entre metales mientras siga en el área. | `Targeting › Aim › magnet_*` |
| Metal bajo los pies | En el aire, si no hay ningún metal útil en pantalla, Q usa el metal que tienes debajo. No hace falta bajar la cámara. | `magnet_underfoot_*` |
| Modo de apuntado | **F2** alterna RETÍCULA (lo que miras) / DIRECCIÓN (Pass 14, según WASD). | `Targeting › aim_mode` |
| Trípode | En el aire, mantén Q sobre un metal debajo de ti. Si no subes deprisa, Acero añade solo 2 metales más que te rodean. | `Steel › Pass 16 Multi-Line` |
| Flotación | Con trípode (nivel 0) o con un solo metal/moneda (nivel 1) te quedas flotando en equilibrio. **Espacio** sube, **Z** baja, **WASD** te desplaza; si te alejas demasiado de encima de tus metales pierdes el equilibrio. | `Steel › Pass 16 Hover` |
| Nivel de flotación | **F4** alterna nivel 0 (solo trípode) / nivel 1 (basta una moneda o un metal). Pensado para desbloquearse con la progresión. | `Steel › hover_level` |
| Q + E a la vez | Empuja un metal y tira de otro. La segunda tecla nunca coge el metal de la primera. Cada tecla queda al 60 %: más control, solo un poco más de fuerza. | `Player › allow_simultaneous_push_pull`, `dual_key_share` en Steel e Iron |
| Visión a través de paredes | Solo metal grande y cercano (≤ 18 m, máx. 3) aparece tras un muro, como un destello tenue en el último tramo del hilo. | `Targeting › Allomantic Sight Through Walls` |

El HUD muestra `ACERO ×3` cuando hay varias líneas, `EQUILIBRIO · TRÍPODE/MONEDA/UN ANCLAJE` al
flotar, y un aviso al pulsar F2/F4. La tarjeta F1 incluye los controles nuevos.

## Cómo funciona la flotación (fidelidad al libro)

En los libros el empuje se debilita con la distancia hasta igualar el peso: ahí se flota. Aquí, solo
mientras flotas, la aceleración hacia arriba es `g · (Z / h)²`, con `h` la altura sobre tus metales
y `Z` la altura de equilibrio. Por debajo de `Z` empuja más que tu peso, por encima menos. Encima hay
dos ayudas de juego, declaradas como tales:

- **Equilibrio** (amortiguación): representa el "mantener el equilibrio" de Kelsier. Es lo que el nivel 1 mejora.
- **Dejar de empujar a tiempo**: si la inercia ya te lleva hasta `Z`, el empuje baja. Sin esto, con la moneda te pasabas ~10 m.

Simulación numérica de la ley (sin motor, solo la ecuación):

| Caso | Resultado |
|---|---|
| Moneda nivel 1 desde el suelo, Z = 14 m | sube a ~15,5 m y se asienta en 14 m en ~3 s |
| Trípode cayendo a 5 m/s | frena y se asienta en ~2–3 s |
| Trípode cayendo a 12 m/s | frena y se asienta en ~3 s |
| Un anclaje subiendo a 4 m/s | se asienta en ~1 s con un pequeño balanceo |

Fuera de la flotación los empujes normales usan la misma curva que antes. Los toques cortos y los
lanzamientos rápidos no forman trípode ni flotación: hace falta mantener Q 0,25 s sin subir a más
de 6 m/s. Con el nivel 0 por defecto, el Coin Jump es idéntico al de Pass 15.

## Varias líneas sin romper el juego

- Todas las líneas de una tecla se reparten la misma fuerza (`multi_line_total_budget = 1`).
- Q + E: 0,6 + 0,6 = 1,2 de la fuerza de una tecla. El tope de velocidad no cambia.
- En el suelo las líneas extra se sueltan: Q en el suelo se comporta como antes.

## Pensado para los demás metales

- `scripts/allomancy/allomantic_hover_model.gd`: matemáticas puras (equilibrio, trípode, reparto de fuerza), sin nodos.
- `MistbornTargetable.would_player_receive_response()`: regla de masa sin aplicar fuerza.
- `Targeting.set_power_lines(dueño, objetivos)`: cualquier poder puede publicar sus líneas activas y se dibujan.
- `Targeting.acquire_secondary_action_target()` y `find_underfoot_steel_targets()`: selección reutilizable.

## No incluido (decisión)

- Masas relativas: sin objetos móviles en el mapa no se notaría.
- Quitar el control aéreo con WASD: se mantiene por comodidad.
- Sonido: el proyecto no tiene archivos de audio.

## Prueba de 15 minutos

1. Arranca, revisa la consola: ningún error de script.
2. Mira a una farola con varias cerca: el rombo no debe saltar entre ellas al mover un poco la cámara. Apunta justo a otra: debe cambiar.
3. Salta desde un tejado mirando al horizonte y mantén Q: debe empujar el metal de debajo.
4. Cae sobre una zona con varios metales en el suelo y mantén Q: `ACERO ×3`, luego `EQUILIBRIO · TRÍPODE`. Espacio sube, Z baja, WASD mueve; al alejarte demasiado caes.
5. F4 → nivel 1. Espacio×2 manteniendo: subes y te quedas flotando sobre la moneda. Suelta: caes.
6. F4 → nivel 0. Espacio×2: el Coin Jump debe sentirse igual que en Pass 15.
7. Mantén E sobre un metal delante y pulsa Q: dos líneas, ninguna sobre el mismo metal.
8. V cerca de un edificio con metal detrás: como mucho 3 destellos tenues, nunca una maraña.
9. F2: el aviso dice DIRECCIÓN; Q/E vuelven a elegir según WASD. F2 otra vez: RETÍCULA.
10. Anota cualquier caso en que Q/E cogieran un metal que no querías (es el dato que más importa).
