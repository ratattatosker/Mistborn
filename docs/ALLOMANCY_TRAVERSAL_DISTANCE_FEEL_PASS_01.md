# ALLOMANCY — TRAVERSAL DISTANCE FEEL PASS 01

## Estado

Pass experimental construido sobre la última versión estable `ALLOMANCY_STEEL_IRON_DISCRETE_IMPULSE_01`.

## Objetivo

Conseguir que un Steel/Iron discreto tenga una distancia de traversal cómoda y creíble, evitando que el alcance de targeting de 45 m se interprete como una promesa de cubrir 45 m en un solo impulso.

## Calibración

- Alcance de selección: `45 m`.
- Distancia cómoda objetivo por Push/Pull: `~12–18 m`.
- Empuje fuerte: `~24 m`.
- Maniobra excepcional: `~30 m`.
- `DISCRETE_PULSE_DURATION = 0.78 s`. Es la interacción se mantiene mientras Q/E está pulsada sobre el objetivo fijado; soltar es obligatorio para poder cambiar de objetivo.
- La curva compartida de falloff conserva respuesta útil a media distancia y reduce la pérdida extrema en el borde del targeting.

## Regla de diseño

El siguiente objetivo puede estar dentro de 45 m y seguir siendo válido para selección, pero el jugador no tiene por qué alcanzarlo en un único Push/Pull. La trayectoria debe favorecer secuencias de `impulso → vuelo → caída → siguiente impulso`.

## Integración

Steel, Iron y cualquier sistema que consuma `MistbornAllomanticForceModel` reciben la misma calibración. No se crean valores de potencia independientes.
