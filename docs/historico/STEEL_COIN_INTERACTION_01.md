> **Vigencia (2026-12-08): HISTÓRICO.** Aunque abajo diga «actual», «current» o «fuente de verdad», este documento ya no describe la build. Lo vigente está en `CURRENT_DOCUMENTATION_INDEX.md`.

# MISTBORN — STEEL + COIN INTERACTION 01

## Contrato actual

La moneda ya no es una mecánica de movimiento independiente. Es una **interacción especial de Steel**.

### Input
- Primer `Space`: salto normal.
- Segundo `Space` durante la ventana de seguimiento: crea una moneda y ejecuta inmediatamente una interacción especial de Steel.
- No se pulsa `Q` para ejecutar esta interacción.
- No existe estado sostenido ni dependencia de mantener pulsado `Space`.

### Causalidad
1. El jugador está ejecutando el salto normal iniciado por el primer `Space`.
2. La segunda pulsación crea una moneda alrededor del pecho, sin depender de la cámara ni del aim.
3. Steel aplica una única interacción a esa moneda en el mismo evento físico.
4. La reacción del jugador se fija hacia arriba; por reciprocidad, la moneda recibe una reacción estrictamente hacia abajo.
5. La moneda queda como objeto físico independiente y puede terminar en el suelo y ser recuperada.

### Arquitectura
- `MistbornSteelController` es quien ejecuta la interacción especial.
- `MistbornTraversalController` solo suministra la moneda y gestiona el inventario/mundo de monedas.
- `MistbornTargetable.apply_allomantic_impulse_interaction()` permite una dirección de reacción explícita para esta interacción post-creación, sin alterar el selector de objetivos.
- La potencia proviene del mismo `MistbornAllomanticForceModel` que Steel/Iron.
- La interacción no crea un tercer sistema de locomoción.

### Regresión crítica
El segundo `Space` debe producir exactamente un evento de Steel sobre la moneda: creación de moneda + reacción hacia abajo de la moneda + reacción hacia arriba del jugador.
