# Allomancy — Coin Jump Space Double Tap 03 (histórico supersedido)

## Regla de input

- Primer `Space`: salto normal y abre una ventana corta de seguimiento.
- Segundo `Space` dentro de la ventana: inicia Coin Jump.
- `Shift` ya no forma parte del Coin Jump.

## Causalidad

La segunda pulsación lanza la moneda mientras el jugador ya está en el aire. La moneda no puede impulsarlo mientras está en el aire: sólo puede activar la respuesta alomántica cuando toca una superficie de suelo válida.

El jugador conserva el control horizontal mediante Player Core. El salto de Coin Jump no crea una segunda dirección de movimiento ni secuestra la cámara.

## Allomantic Sight

Los overlays de Allomantic Sight se añaden primero al árbol antes de copiar su `global_transform`; el `_process` sólo sincroniza transformaciones cuando source y highlight siguen dentro del SceneTree. Esto evita las condiciones de `is_inside_tree()` asociadas a la construcción del highlight.


## Estado
Esta especificación queda supersedida por `ALLOMANCY_COIN_JUMP_SPACE_HOLD_04`: la segunda pulsación de Space ahora debe mantenerse para sostener la reacción y soltarla para detenerla.
