> NOTE: Any historical reference here to vertical recovery as a target-selection priority is superseded. Vertical preference is now implemented after Steel target acquisition as a mechanical force assist.

# Allomancy — Steel/Iron Targeting Core 02

## Estado
Vigente en la build experimental actual.

## Contrato de adquisición
1. Un controller solicita al Targeting una adquisición explícita para `steel` o `iron`.
2. Targeting aplica una sola lista de candidatos válida para esa acción.
3. El candidato debe respetar rango, línea de visión y compatibilidad específica con la acción. En adquisición direccional aérea, la pantalla no es una barrera.
4. En aire, si existe WASD, cualquier reacción horizontal que apunte hacia atrás queda descartada por completo.
5. Entre los candidatos compatibles, la prioridad es jerárquica: alineación horizontal con la dirección deseada > legibilidad en pantalla > distancia > prioridades autorales. La vertical no participa.
6. El controller fija el resultado como objetivo de acción.
7. Mientras Q/E permanezca mantenida, ningún sistema vuelve a adquirir ni reemplaza ese objetivo.
8. Soltar Q/E termina la acción; una nueva pulsación vuelve a permitir adquisición.

## Prohibiciones
- No retargeting silencioso mientras Q/E está mantenida.
- No doble selección durante la misma pulsación.
- No usar una ruta distinta de selección para Steel e Iron al comenzar una acción.
- No permitir manual cycle que introduzca un target que la autoridad de traversal habría descartado por dirección.

## Nota de implementación
La selección es una heurística de feel, no una ecuación Cosmere literal. El valor de 80° no está fijado: sólo permanece como referencia histórica de diseño.
