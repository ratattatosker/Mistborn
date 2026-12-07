# MISTBORN — ALLOMANCY TRAVERSAL FEEL PASS 02

## Purpose

Corrección de comportamiento observada en runtime: el Coin Jump del Feel Pass 01 había
cruzado la frontera entre potente y controlable.

Esta iteración conserva la fantasía de traversal de héroe de las referencias Insomniac/Mirror's Edge/Mario-Celeste,
pero devuelve el movimiento a un envelope jugable y establece una regla simple: **no hay límite artificial de monedas;
cada moneda individual sólo puede afectar al jugador dentro del mismo alcance alomántico compartido por Steel e Iron**.

## Ajuste de feel

| Parámetro | Feel Pass 01 | Feel Pass 02 |
|---|---:|---:|
| Lanzamiento de moneda | 28 m/s | 18 m/s |
| Reacción inicial | 28 m/s | 17 m/s |
| Máxima velocidad vertical | 55 m/s | 36 m/s |
| Fuerza continua Coin Jump | 1.85× | 0.62× |
| Límite de velocidad de Coin Jump | 70 m/s global | 42 m/s propio |

El objetivo no es hacer Coin Jump débil. Debe superar claramente al salto normal y conservar capacidad de traversal,
pero sin producir una aceleración que domine el control del jugador o la cámara.

## Límite compartido de alcance

No existe una reserva de una sola moneda. El jugador puede lanzar varias monedas y utilizar nuevas monedas aunque otras
permanezcan en el mundo. La restricción es espacial y causal: **cada moneda sólo puede producir Coin Jump mientras la
distancia jugador → moneda sea menor o igual que `MistbornAllomanticForceModel.SHARED_RANGE`**.

Ese valor es el mismo que utilizan Steel e Iron (`45 m`). No se mantiene un segundo límite independiente para Coin Jump.

Así se evita que una moneda sea válida a distancias arbitrarias sin impedir el comportamiento natural de lanzar nuevas
monedas. La cadena perceptible sigue siendo **moneda → Push → reacción → trayectoria**.

## Referencia de diseño

Se adapta de Insomniac la prioridad de sensación, impulso inmediato, preservación de momentum y asistencia invisible;
se toma de Mario/Celeste la legibilidad y controlabilidad del salto. No se copian código, assets o contenido propietario.

## QA

`tests/player_core_playtest.gd` añade:

- `ALLOMANCY_COIN_JUMP_POWER` — comprueba que la velocidad y altura están dentro de un envelope de traversal fuerte pero controlado;
- `ALLOMANCY_COIN_JUMP_MULTI_COIN_RANGE` — comprueba que varias monedas pueden iniciar Coin Jump.
- `ALLOMANCY_COIN_JUMP_RANGE_GUARD` — comprueba que el alcance de Coin Jump coincide exactamente con Steel/Iron.

Este test no certifica el feeling subjetivo final; sí bloquea la regresión de potencia descontrolada y del multi-coin spam.


## Supersedido por Coin Floor Gate 01

La regla vigente reemplaza cualquier lectura anterior de single-coin o de reacción mientras la moneda está en el aire. La moneda puede lanzarse y coexistir con otras, pero no produce reacción alomántica hasta tocar físicamente el piso.


## Superseded by Coin Jump Control Simplification

The numerical Coin Jump force model from this document is no longer authoritative. Coin Jump now uses a
Player-Core jump impulse plus a visually authored downward coin throw. This is deliberate: the project authority
is the perceived Mistborn result, not literal force simulation. The player retains normal horizontal air steering,
aerial Coin Jump activation is rejected, and the thrown coin only becomes an Allomantically armed source after
physical floor contact.
