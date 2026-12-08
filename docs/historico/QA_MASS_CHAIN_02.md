# QA — Binary Mass Chain 02

## Objetivo
Verificar que la relación de masa use una cadena de bloqueo direccional completa y no el simple contacto.

## Casos

### A. Moneda libre
`moneda (0.03 kg)` sin bloqueo en la dirección del Steel/Iron.
Esperado: masa efectiva = `0.03 kg`.

### B. Moneda sobre suelo, Steel hacia abajo
`moneda → suelo`.
Esperado: el suelo se reconoce como bloqueador y masa efectiva = `0.03 + STATIC_EFFECTIVE_MASS`.

### C. Moneda sobre caja sobre suelo
`moneda → caja → suelo`.
Esperado: masa efectiva = `moneda + caja + suelo`. La cadena no se detiene después del primer bloqueador.

### D. Iron horizontal sobre moneda en suelo
La moneda toca el suelo, pero el suelo no bloquea el desplazamiento horizontal solicitado.
Esperado: el suelo no aporta masa. La moneda sigue siendo ligera y el objetivo recibe la interacción.

### E. Cadena sin mundo
`A → B → C`, todos dinámicos y alineados.
Esperado: masa efectiva = `A + B + C` si cada contacto bloquea la dirección.

### F. Protección contra ciclos
Una geometría que pueda ser detectada repetidamente no debe sumar dos veces el mismo `RID`.
Esperado: cada cuerpo aparece una sola vez y el recorrido termina por profundidad máxima o falta de nuevo bloqueo.
