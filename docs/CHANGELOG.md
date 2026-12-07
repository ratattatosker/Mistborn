# CHANGELOG

## Iron quadratic propulsor — historical
- Iron mantiene un vector de propulsión fijo durante cada acción sostenida.
- La magnitud de la fuerza usó una rampa cuadrática de acercamiento (`boost=1.15`) en la iteración 001; esa aplicación global fue reemplazada.
- Soltar E conserva el momentum generado.

## Iron upper-cone quadratic assist — active
- Fuera del cono superior, Iron usa exactamente la potencia base compartida con Steel.
- Dentro de un cono de 45° centrado en `UP`, la asistencia cuadrática puede aumentar progresivamente la potencia hasta `2.15x` cerca del objetivo.
- La condición del cono se fija al adquirir el objetivo; no se recalcula durante el viaje.

# Changelog
- Binary mass chain: directional blockers now propagate recursively through multiple bodies; contact alone never adds mass, and static world geometry terminates the chain as the heavy end.

- Iron inertial release pass: hold E accelerates toward a fixed target; releasing before arrival preserves the current momentum/heading for 0.14 s against immediate air steering. Holding E through arrival still relies on physical collision.

## Iron Fixed-Vector Propulsor 001
- Iron now captures a single player-to-target propulsion vector at acquisition.
- Held Iron owns the player's trajectory; normal steering and gravity cannot bend the active line.
- Release preserves the velocity reached on that line and returns control to normal movement.

## Iron Fixed-Vector Propulsor 001
- Iron now captures one player-origin to target vector at acquisition.
- While held, Iron owns the full player trajectory along that fixed vector; WASD and gravity cannot curve it.
- Existing velocity is projected onto the vector, then propulsion accelerates along that same line.
- Release still preserves the achieved momentum and re-enables normal steering after the existing short protection window.
