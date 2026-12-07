# MISTBORN — BIBLIOTECA 01: DIRECCIÓN ARTÍSTICA Y REGLAS SUPERIORES

Este documento es una especificación de producción derivada de la Biblia
Maestra de Dirección Artística de Luthadel.

## Regla

No se debe implementar esta biblioteca como aleatoriedad sin
restricciones. Cada pieza debe pertenecer a una familia visual, tener
compatibilidades y ser validada dentro del conjunto urbano.

## Flujo obligatorio

1.  Referencias.
2.  Extracción de rasgos.
3.  Exploración.
4.  Selección.
5.  Diseño modular.
6.  Blockout.
7.  Modelado.
8.  Material.
9.  Variantes.
10. Integración.
11. Gameplay.
12. Iluminación.
13. Optimización.
14. Validación.
15. Aprobación.

## Datos mínimos

Cada recurso debe tener:

- ID estable.
- Familia.
- Distrito.
- Clase social.
- Función.
- Escala.
- Material.
- Compatibilidades.
- Incompatibilidades.
- Variantes.
- Desgaste.
- Coste.
- Colisión.
- Estado de aprobación.

## Criterio artístico

La pieza debe leerse a tres escalas:

- macro: silueta;
- medio: forma y función;
- micro: superficie y desgaste.

La variación debe parecer humana y consecuencia de historia, no ruido
matemático.

## Criterio Mistborn

Si la pieza contiene metal, debe clasificarse como:

- ambiental;
- utilizable;
- traversal.

No todo metal debe ser objetivo prioritario.

## Criterio técnico

Compartir recursos siempre que sea posible. Evitar scripts individuales
para decoración estática. Las colisiones y Targetables sólo existen
cuando tienen una función real.

## Criterio de aprobación

La pieza no se aprueba si:

- parece un prefab genérico;
- rompe escala;
- contradice la familia;
- genera repetición obvia;
- crea una oportunidad Allomántica falsa;
- consume presupuesto sin aportar lectura.

Consultar la Biblia Maestra para el procedimiento detallado de esta
biblioteca.
