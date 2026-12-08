# ADR 0001 — Una sola autoridad del tiempo, con leases

**Estado:** aceptada (Pass 20).

## Contexto
El Foco, la rueda de metales y efectos futuros (hit-stop) quieren ralentizar el juego. Si cada uno escribe `Engine.time_scale`, el ratón, la cámara y la interfaz también se ralentizan. Además, el último que escribe borra lo que pidió el anterior: al soltar la rueda en pleno Foco, el tiempo volvía a 1×.

## Decisión
- `Engine.time_scale` se queda en 1,0 siempre.
- `MistbornWorldTimeController` es el único que decide la escala. Cada sistema pide un *lease* con nombre: `request_lease(&"focus", mundo, jugador)`.
- Hay dos canales: el mundo (monedas, ceniza, bruma, PNJ) y el jugador. La escala efectiva de cada canal es la del lease más lento activo.
- Soltar un lease solo quita esa petición. Sin leases, los dos canales vuelven a 1,0 con una transición corta.

## Consecuencias
- Cualquier actor nuevo que deba ir a cámara lenta tiene que implementar `set_world_time_scale()` y registrarse con `register_affected_node()`.
- El Foco y la rueda se combinan sin pisarse; lo comprueba `pass20_systems_playtest` (`_test_time_leases_compose`).
- Escribir `Engine.time_scale` en cualquier script es un error.
