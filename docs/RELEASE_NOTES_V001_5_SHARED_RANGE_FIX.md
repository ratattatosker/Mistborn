# Mistborn 001/5 — Shared Allomantic Range Fix

## Coin Jump

- Coin Jump no tiene una distancia de 80 m ni una distancia propia.
- Su rango efectivo se sincroniza con el mismo límite usado por Steel e Iron.
- El proyecto calcula ese rango compartido tomando el límite común más restrictivo de Targeting, Steel e Iron.
- No se cambia la naturaleza balística del impulso ni se añade frenado por altura.

**Estado:** implementado a nivel de código; validar en runtime.

## Regression restoration — character orientation

- Restored the character visual forward offset to 180 degrees, matching the previously validated locomotion presentation fix.
- The shared Steel/Iron/Coin Jump range change must not alter character orientation or animation behavior.

**State:** restored in implementation; validate in runtime.
