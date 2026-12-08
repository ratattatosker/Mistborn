# Glosario

Términos del proyecto y su nombre en el código. Si un término cambia, se cambia aquí primero.

## Canon (libros)
| Término | En el código | Qué es |
|---|---|---|
| Acero | `steel`, Q | Empujar metal lejos de ti (o a ti lejos del metal). |
| Hierro | `iron`, E | Tirar del metal hacia ti (o de ti hacia el metal). |
| Peltre | `pewter` | Fuerza, aguante y curación; el cuerpo quema peltre para curarse. |
| Estaño | `tin` | Sentidos: ver en la bruma y oír. Avivado, amortigua el dolor. |
| Zinc, Latón, Cobre, Bronce | `zinc`, `brass`, `copper`, `bronze` | Existen en reservas y rueda; aún sin poder. |
| Quemar / avivar | `burning` / `flaring` | Usar un metal a ritmo normal / a más ritmo y más coste. |
| Visión alomántica | `Sight`, V | Las líneas azules hacia el metal cercano. |
| Frasco | `vial`, `MistbornFlaskController` | Copas de metal en alcohol. Rellena metal; no cura. |
| Bruma | `mist_volume` | La niebla nocturna de Luthadel. |

## Diseño propio (no canon)
| Término | En el código | Qué es |
|---|---|---|
| Foco alomántico | `allomantic_focus`, Ctrl | Tiempo bala para decidir en el aire. Ayuda de juego. |
| Coin Jump | `traversal_controller` | Soltar una moneda y empujarla para despegar. |
| Trípode | `hover`, F4 | Flotar empujando varios anclajes bajo los pies. |
| Al límite | `critical` | Con Peltre, un golpe mortal te deja a 1 de vida mientras gastas peltre. |
| Refugio | `MistbornRefuge` | Punto de descanso: vida llena, frascos llenos, punto de reaparición. |
| Medidor de detección | `awareness` (0–1) | Lo que un guardia te ha notado. Llega a 1 solo si te ve. |

## Arquitectura
| Término | En el código | Qué es |
|---|---|---|
| Lease | `request_lease` / `release_lease` | Petición con nombre de ralentizar el tiempo. Ver ADR 0001. |
| Canal mundo / jugador | `world_scale` / `player_scale` | Las dos escalas de tiempo independientes. |
| Router | `MistbornAllomancyRouter` | Decide qué hacen V, Ctrl y Tab según el metal elegido. |
| Metal elegido | `selected_metal` | El metal al que se refieren V y Ctrl. Q/E siempre son Acero/Hierro. |
| Anclaje | `MistbornTargetable` | Cualquier metal que Acero/Hierro pueden usar. |
| Bus de sonido | `MistbornSoundBus` | Reparte sonidos a los oyentes con posición estimada. |
| Posición estimada | `estimated_position` | Dónde *cree* el oyente que sonó algo; lleva error. |
| Pool de monedas | `MistbornCoinPool` | Reutiliza monedas; recicla las viejas por encima del tope. |
| Pass | carpeta `docs/PASS_*` | Cada entrega numerada del proyecto. |
