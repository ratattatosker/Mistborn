> **Histórico supersedido (2026-10-08).** La implementación actual ya no usa impulsos para Coin Jump. Consultar `STEEL_COIN_SUSTAINED_PUSHPULL_001.md` y `CURRENT_ALLOMANCY_SPEC.md`.

# MISTBORN — ALLOMANCY COIN JUMP SHARED RESPONSE 02

## Regla vigente

Coin Jump ya no usa una velocidad vertical propia ni una fórmula alternativa de potencia.
Cuando la moneda lanzada hacia el piso toca una superficie de suelo válida, Coin Jump reutiliza
**el mismo camino de interacción de Steel sobre esa misma moneda**:

- `MistbornTargetable.apply_allomantic_interaction(&"steel", player, delta, HERO_STRENGTH, false)`
- misma `MistbornAllomanticForceModel`
- misma `HERO_STRENGTH`
- misma `force_magnitude(distance, strength)`
- mismo límite de 45 m
- mismo techo común de 50 m/s

El único recorte es temporal: la respuesta se libera después de `HERO_BURST_DURATION` para conservar
un evento corto, legible y controlable. Eso cambia la duración, no la potencia instantánea del modelo.

## Causalidad

1. `Space + Space` se inicia con un salto normal; la segunda pulsación durante la ventana de seguimiento crea la moneda.
2. Se lanza una moneda hacia abajo.
3. Mientras está en el aire, la moneda **no puede impulsar** al jugador.
4. Al tocar el piso, la moneda pasa a ser el objetivo de la reacción.
5. El jugador recibe exactamente la respuesta alomántica que recibiría al hacer Steel sobre esa moneda.
6. El control horizontal del Player Core sigue siendo del jugador; Coin Jump no añade una dirección de avance.

## Razón

El objetivo es eliminar cualquier divergencia entre "hacer Coin Jump" y "empujar esa misma moneda hacia el suelo".
Si la autoridad compartida cambia, ambos caminos cambian juntos porque Coin Jump reutiliza el mismo método de Steel.

## QA

`ALLOMANCY_COIN_JUMP_POWER` comprueba reacción sólo después del contacto con el suelo.
`ALLOMANCY_COIN_JUMP_FLOOR_GATE` comprueba que no exista reacción vertical prematura mientras la moneda está en el aire.
