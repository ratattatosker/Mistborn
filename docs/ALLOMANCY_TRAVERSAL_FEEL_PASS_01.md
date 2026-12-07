# MISTBORN — ALLOMANCY TRAVERSAL FEEL PASS 01

## Purpose

Esta intervención corrige una regresión de feeling detectada al primer playtest real:
Coin Jump, Steel e Iron tenían una reacción demasiado débil para funcionar como traversal de héroe.

No se añade un sistema nuevo. Se reconstruye el mismo sistema de reacción para cumplir la definición existente
del Roadmap Maestro.

## Patrones adaptados desde los referentes del proyecto

### Insomniac / Spider-Man
- reacción inmediata al input;
- aceleración de héroe en vez de desplazamiento lento;
- conservación de momentum al soltar la acción;
- rango útil y target estable;
- cámara más abierta a mayor velocidad;
- asistencia invisible permitida para conservar intención y continuidad.

### Mirror's Edge / Naughty Dog
- control aéreo suficientemente fuerte para corregir trayectoria;
- movimiento que conserva momentum sin convertir la corrección en teletransporte;
- grounding sigue separado del movimiento alomántico.

### Mario / Celeste
- el lanzamiento debe ser inmediatamente legible y controlable;
- la tolerancia de input existente permanece;
- Coin Jump no usa la lógica de un doble salto genérico.

## Cambios de implementación

| Sistema | Antes | Ahora |
|---|---:|---:|
| Rango compartido | 32 m | 45 m |
| Fuerza base alomántica | 1450 N | 4000 N |
| Límite de velocidad de traversal | 34 m/s | 70 m/s |
| Steel hero strength | 1.0 efectiva | 1.2× |
| Iron hero strength | 1.0 efectiva | 1.2× |
| Coin Jump lanzamiento de moneda | 13.5 m/s | 28 m/s |
| Coin Jump reacción inicial | 6.2 m/s | 28 m/s |
| Coin Jump máximo vertical | 13.5 m/s | 55 m/s |
| Coin Jump fuerza continua | 0.65× | 1.85× |
| Control aéreo durante traversal | 5.5 | 9.0 |
| FOV máximo traversal | 83° | 92° |

Los valores son parámetros de gameplay. No representan una ecuación literal del Cosmere.

## Dirección canónica

Steel continúa siendo una **expulsión**: el metal recibe el Push y el Mistborn recibe la reacción contraria.

Iron continúa siendo una **atracción del metal hacia el Mistborn** y, por reacción, una respuesta del Mistborn hacia el metal.

No se añadió frenado automático ni llegada guionizada.

Coin Jump sigue la cadena perceptual:

**moneda → lanzamiento → Push → reacción → trayectoria**

## Aceptación técnica añadida

`tests/player_core_playtest.gd` incorpora tres regresiones de potencia:

- `ALLOMANCY_STEEL_POWER`
- `ALLOMANCY_IRON_POWER`
- `ALLOMANCY_COIN_JUMP_POWER`

Estas pruebas no certifican el feel subjetivo. Su objetivo es impedir que futuras correcciones vuelvan a convertir las fuerzas en un sistema demasiado débil.
