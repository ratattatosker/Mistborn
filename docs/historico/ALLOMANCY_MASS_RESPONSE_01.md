# ALLOMANCY — MASS RESPONSE 01

## Objetivo

Steel e Iron deben comunicar una relación de masa: un metal muy ligero reacciona mucho más que el Mistborn, mientras un anclaje pesado o estático provoca principalmente la reacción del Mistborn. La implementación es una aproximación de gameplay, no una ecuación literal del Cosmere.

## Autoridad compartida

`MistbornAllomanticForceModel.BASE_FORCE_NEWTONS = 1450 N` sigue siendo la única magnitud de fuerza base. La masa no crea una segunda potencia: reparte cómo se manifiesta esa misma interacción entre jugador y objetivo.

## Reparto de reacción

La curva `player_reaction_share()` usa la masa del jugador y la masa efectiva del objetivo. La respuesta del jugador aumenta con la masa del objetivo. El objetivo recibe la respuesta complementaria.

- moneda/proyectil: `0.03 kg`;
- objeto metálico urbano: `25 kg`;
- objeto pequeño: `8 kg`;
- personaje: `75 kg`;
- anchor estático: masa efectiva `1,000,000 kg`.

El mínimo de reacción del jugador es 8% para evitar que un objeto extremadamente ligero lo deje visualmente inmóvil.

## Inercia y respuesta

No existe redirección automática de la velocidad previa del jugador. `player_reaction_share` sólo reparte cuánto de la interacción se expresa en el jugador frente al objetivo; la inercia previa se conserva.

## Resultado esperado

Iron sobre una moneda: la moneda debe salir hacia el Mistborn y el Mistborn sólo desplazarse modestamente. Steel sobre una moneda: la moneda debe recibir la reacción dominante y el jugador una reacción pequeña. Sobre una farola/metal urbano, la reacción del jugador debe ser claramente mayor. Sobre un anchor estático, la reacción debe ser casi totalmente del jugador.

## Alcance

Este pass cambia únicamente el reparto de reacción y la masa declarada de objetivos. No modifica targeting, cámara, inputs ni la fuerza base compartida. Las acciones que reutilizan `apply_allomantic_interaction()` heredan esta regla.

## Soporte y bloqueo

Complementada por `docs/historico/ALLOMANCY_MASS_SUPPORT_RESPONSE_01.md`: un target puede estar bloqueado por un cuerpo más pesado en la dirección de la interacción. En ese caso, el sistema usa la masa efectiva del soporte para calcular la reacción del jugador y evita empujar artificialmente al target dinámico a través de su soporte.
