# ALLOMANCY — MASS + SUPPORT RESPONSE 02

## Regla vigente

La respuesta de masa es binaria y la masa efectiva se construye por **bloqueo direccional**, nunca por simple contacto.

Para un objetivo seleccionado, Steel/Iron primero determina la dirección en la que ese objetivo intentaría desplazarse. Si un cuerpo bloquea esa dirección, su masa se suma a la del objetivo. El sistema continúa recorriendo la cadena en la misma dirección:

`masa efectiva = objetivo + bloqueador 1 + bloqueador 2 + ...`

La cadena termina cuando no hay otro bloqueo válido, cuando se alcanza un `StaticBody3D` del mundo/suelo o cuando se alcanza el límite de profundidad de seguridad.

## Qué significa bloqueo

El cuerpo siguiente solo cuenta si la superficie encontrada se opone a la dirección solicitada. Estar tocando una superficie por sí solo no añade masa. Por eso una moneda sobre el suelo no se vuelve pesada para un Iron horizontal: el suelo no bloquea ese movimiento horizontal.

En cambio, Steel intentando mover esa misma moneda directamente hacia abajo sí encuentra al suelo como bloqueador y lo añade a la cadena.

## Ejemplos

- moneda libre: `0.03 kg`.
- moneda contra suelo: `0.03 + 1,000,000 kg` de soporte estático.
- A contra B, y B contra suelo: `masa A + masa B + 1,000,000 kg`.
- A contra B contra C dinámicos: `masa A + masa B + masa C`, siempre que cada eslabón bloquee la dirección.
- una moneda en el suelo atraída lateralmente por Iron: el suelo no se suma porque no bloquea la dirección lateral.

## Implementación

`MistbornTargetable._get_blocking_support_mass()` recorre la cadena hasta `MAX_BLOCKING_CHAIN_DEPTH`. Cada cuerpo ya visitado queda excluido del siguiente raycast para evitar ciclos. Los nombres y masas de los eslabones se conservan en metadata de depuración.

`StaticBody3D` usa `STATIC_EFFECTIVE_MASS = 1,000,000 kg` y cierra la cadena, evitando atravesar geometría del mundo para buscar cuerpos detrás.

## QA previsto

El caso mínimo de aceptación es una cadena `objetivo → cuerpo dinámico → suelo`: la masa efectiva debe contener los tres componentes y la comparación binaria debe ejecutarse con esa suma.
