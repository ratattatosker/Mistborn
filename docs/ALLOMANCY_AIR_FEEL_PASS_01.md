# Allomancy — Air Feel Pass 01

## Objetivo
Corregir dos sensaciones reportadas en runtime: Steel/Iron demasiado agresivos durante la caída y Coin Jump con demasiada inercia/altura, sin tocar la autoridad de fuerza compartida.

## Steel / Iron — caída controlada
Mientras Q/E permanece mantenida sobre el objetivo ya fijado y el jugador está descendiendo, la gravedad mundial sigue siendo `9.81 m/s²`; sólo se reduce su efecto sobre el Player a `48%` y se limita la velocidad de caída a `10 m/s`. No es una nueva gravedad de Scadrial: es asistencia invisible de control. Al soltar Q/E, vuelve inmediatamente la gravedad normal. Una nueva pulsación puede volver a aportar una reacción ascendente.

## Coin Jump — interacción especial Space + Space
Coin Jump conserva `Space + Space`, la moneda como causa visual y el contrato de mantener/soltar Space. La fuerza Allomántica compartida no cambia. Sólo esta interacción recibe dos ayudas de feel:

- amortiguación horizontal exclusiva de `4.8 s^-1`, con techo horizontal de `8.5 m/s`;
- techo vertical suave de `12 m` sobre el punto donde la moneda queda armada, con zona progresiva de `4 m`.

El techo no es un collider ni una pared invisible. Cerca del límite se frena gradualmente la componente ascendente y se añade una pequeña respuesta descendente. El objetivo es impedir el aspecto de jetpack/ascensor manteniendo control y causalidad visual.

## No cambia
- `BASE_FORCE_NEWTONS = 1450 N`
- `HERO_STRENGTH = 1.20`
- `MAX_TRAVERSAL_SPEED = 34 m/s`
- rango alomántico de `45 m`
- masa/reacción
- gravedad mundial del Player
- targeting y cámara

## QA
`ALLOMANCY_AIR_FEEL_CONTRACT` comprueba la configuración de la asistencia de caída, la amortiguación de Coin Jump y su techo suave.

## Estado
Corrección/feel de sistemas existentes; no consume prompt de producción.
