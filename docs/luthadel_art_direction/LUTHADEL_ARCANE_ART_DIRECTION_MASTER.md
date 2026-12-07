# MISTBORN — BIBLIA MAESTRA DE DIRECCIÓN ARTÍSTICA Y BIBLIOTECAS DE LUTHADEL

## Sistema de producción visual inspirado en los principios de Fortiche/Arcane, adaptado a Mistborn

**Estado:** Documento de dirección y producción  
**Proyecto:** Mistborn 002  
**Ámbito:** Luthadel — arquitectura, ciudad, materiales, iluminación,
props, metal, traversal y pipeline procedural  
**Regla principal:** Canon se evalúa por la experiencia que recibe el
jugador. La implementación interna puede usar cualquier técnica
necesaria mientras el resultado percibido sea coherente con Mistborn.

------------------------------------------------------------------------

# 0. PROPÓSITO

Este documento convierte la investigación de la dirección artística de
*Arcane* y del proceso de Fortiche/Riot en un sistema de producción
aplicable a Luthadel.

No pretende copiar *Arcane*. No se deben copiar diseños concretos,
personajes, edificios, texturas, logos, composiciones o assets
propietarios. La meta es reproducir **principios de producción**:

- 3D como base espacial.
- Diseño gráfico deliberado.
- Textura y superficie con intervención artística.
- Imperfección humana controlada.
- Siluetas claras.
- Contraste entre familias visuales.
- Arquitectura que cuenta historia.
- Entornos tratados como escenarios activos, no como fondos.
- Diseño iterativo desde boceto hasta implementación.
- Composición, color y luz como parte del diseño.
- Integración de 2D/3D cuando sea útil.
- Reglas de identidad por distrito.
- Variación controlada en lugar de aleatoriedad.

Fortiche ha descrito su firma como una combinación de 2D y 3D y una
filosofía de “imperfección humana”; también ha explicado que los
fondos/entornos se construyen en 3D pero reciben tratamiento pictórico y
que las decisiones de estilo se consideran desde la fase de concepto.
Netflix documenta además que diseños individuales de Arcane pueden pasar
por numerosas iteraciones antes de llegar al resultado final. \[Fuentes
al final.\]

La consecuencia para Mistborn es importante:

> **No construiremos primero una ciudad técnicamente correcta y luego
> intentaremos “ponerle estilo”. El estilo debe existir desde la
> biblioteca que genera cada edificio.**

------------------------------------------------------------------------

# 1. PRINCIPIOS INNEGOCIABLES

## 1.1 La ciudad no es un conjunto de prefabs

Un generador que elige aleatoriamente:

- ancho,
- altura,
- ventana,
- puerta,
- tejado,

no produce automáticamente una ciudad artística.

El sistema debe tener **gramática**.

La gramática determina qué combinaciones son legales.

Ejemplo:

- una fachada obrera puede aceptar tres tipos de ventana;
- sólo dos de esos tipos aceptan balcones;
- cierto tejado sólo aparece en edificios de determinada altura;
- un comercio puede tener un toldo, pero no todos;
- una esquina puede recibir una cornisa especial;
- un edificio reparado puede tener material secundario distinto;
- una fachada industrial puede mostrar más metal que una vivienda.

La aleatoriedad sólo selecciona dentro de un conjunto previamente
diseñado.

------------------------------------------------------------------------

## 1.2 Cada elemento debe tener una razón

Cada objeto debe responder al menos una pregunta:

1.  ¿Es estructural?
2.  ¿Es funcional?
3.  ¿Cuenta historia?
4.  ¿Ayuda a leer el espacio?
5.  ¿Ayuda al gameplay?
6.  ¿Ayuda a la iluminación/composición?
7.  ¿Ayuda a la escala?
8.  ¿Ayuda a distinguir una zona?

Si la respuesta es “ninguna”, el objeto debe eliminarse.

------------------------------------------------------------------------

## 1.3 Imperfección controlada

No se debe usar ruido aleatorio para simular arte.

La imperfección debe ser **dirigida**:

- una ventana ligeramente desalineada;
- un ladrillo reparado;
- una tabla sustituida;
- una cornisa irregular;
- pintura desgastada en zonas de contacto;
- una puerta con reparación;
- una tubería añadida posteriormente;
- una fachada que no coincide exactamente con su vecina.

Regla:

> La imperfección debe parecer consecuencia de construcción,
> mantenimiento o historia.

Nunca:

> “el algoritmo movió cosas al azar”.

------------------------------------------------------------------------

## 1.4 La silueta importa más que el microdetalle

A distancia, el jugador debe reconocer:

- altura;
- masa;
- tejado;
- chimenea;
- esquina;
- torre;
- puente;
- estructura industrial.

Si un edificio sólo se ve interesante a dos metros, está mal diseñado
para el nivel.

------------------------------------------------------------------------

## 1.5 Tres escalas de detalle

Todo asset debe evaluarse en:

### Macro

Se ve desde lejos.

- volumen;
- silueta;
- color dominante;
- altura;
- relación con skyline.

### Medio

Se ve desde una calle o azotea.

- ventanas;
- puertas;
- balcones;
- cornisas;
- letreros;
- tuberías.

### Micro

Se ve al acercarse.

- pintura;
- grietas;
- tornillos;
- desgaste;
- pequeños objetos.

No se debe invertir el presupuesto.

------------------------------------------------------------------------

# 2. ARQUITECTURA DE LAS BIBLIOTECAS

Cada biblioteca tendrá cinco capas:

## Capa A — Datos

Define:

- nombre;
- categoría;
- tamaño;
- compatibilidades;
- restricciones;
- material;
- función;
- coste;
- etiquetas.

## Capa B — Geometría

El mesh modular.

## Capa C — Apariencia

Materiales, texturas, decals y variaciones.

## Capa D — Reglas

Dónde puede colocarse.

## Capa E — Validación

Comprueba que la combinación:

- no rompe geometría;
- no rompe navegación;
- no crea objetivos Allománticos falsos;
- no excede presupuesto;
- mantiene identidad visual.

------------------------------------------------------------------------

# 3. ESTRUCTURA DE CARPETAS

Propuesta:

``` text
assets/
  luthadel/
    architecture/
      facade/
      wall/
      corner/
      floor/
      roof/
      window/
      door/
      balcony/
      stair/
      trim/
      chimney/
    materials/
      stone/
      brick/
      wood/
      plaster/
      metal/
      glass/
      pavement/
    urban/
      street/
      alley/
      sewer/
      drainage/
      lamp/
      railing/
      bridge/
    props/
      commerce/
      residential/
      industrial/
      street/
      utility/
    signage/
    decals/
    lighting/
    landmarks/
    traversal/
    references/
    concepts/
    validation/
```

Scripts:

``` text
scripts/
  luthadel/
    building_generator.gd
    facade_library.gd
    material_library.gd
    prop_library.gd
    street_generator.gd
    urban_block_generator.gd
    landmark_library.gd
    allomantic_anchor_library.gd
```

No se debe crear todavía toda esta infraestructura de código sólo por
crearla. Primero se validan las bibliotecas visuales y las reglas;
después se automatiza lo estable.

------------------------------------------------------------------------

# 4. BIBLIOTECA 01 — REGLAS DE DIRECCIÓN ARTÍSTICA

## Objetivo

Esta es la biblioteca superior. No contiene meshes: contiene reglas.

Debe registrar:

- familias visuales;
- proporciones;
- colores;
- materiales;
- formas;
- densidad;
- ornamentación;
- desgaste;
- iluminación;
- clase social;
- función urbana.

## Procedimiento

### Paso 1

Definir el distrito.

Ejemplos:

- residencial obrero;
- comercial;
- industrial;
- administrativo;
- noble.

### Paso 2

Asignar un vocabulario.

Para cada distrito:

- 3–6 formas dominantes;
- 3–5 materiales principales;
- 2–4 materiales secundarios;
- 1–3 familias de ventanas;
- 1–3 familias de puertas;
- 2–4 perfiles de tejado;
- 1 lenguaje de ornamentación.

### Paso 3

Definir prohibiciones.

Ejemplo:

Una zona obrera no debe recibir accidentalmente:

- ornamentación noble;
- piedra pulida excesivamente limpia;
- fachadas demasiado monumentales.

### Paso 4

Crear una hoja de validación.

Cada edificio recibe:

- `district_family`
- `social_class`
- `construction_era`
- `material_family`
- `height_class`
- `roof_family`
- `ornament_level`
- `wear_level`
- `metal_density`

------------------------------------------------------------------------

# 5. BIBLIOTECA 02 — GRAMÁTICA ARQUITECTÓNICA

## Objetivo

Convertir referencias visuales en reglas reproducibles.

## Componentes

### Base

- zócalo;
- planta baja;
- cuerpo;
- coronación.

### Repetición

- módulo de ventana;
- módulo de muro;
- módulo de balcón.

### Terminación

- cornisa;
- alero;
- parapeto;
- tejado.

### Singularización

- esquina;
- entrada;
- comercio;
- elemento estructural.

## Regla

Un edificio debe poder describirse como:

``` text
BASE
+ PLANTA_BAJA
+ CUERPO_REPETIBLE
+ CORONACIÓN
+ ROOF
+ VARIACIÓN
+ DESGASTE
+ PROPS
```

Nunca como:

``` text
RANDOM_BUILDING()
```

------------------------------------------------------------------------

# 6. BIBLIOTECA 03 — FACHADAS

## Objetivo

Crear fachadas variadas que sigan una identidad común.

## Familias

Crear como mínimo:

- fachada estrecha;
- fachada media;
- fachada ancha;
- esquina;
- fachada comercial;
- fachada de taller;
- fachada de almacén;
- fachada residencial;
- fachada institucional;
- fachada singular.

## Para cada módulo

Registrar:

- ancho;
- alto;
- profundidad;
- número de plantas;
- ventanas compatibles;
- puertas compatibles;
- balcones compatibles;
- cornisas compatibles;
- tejados compatibles;
- materiales compatibles;
- clases sociales compatibles.

## Procedimiento

1.  Modelar la masa.
2.  Revisar silueta.
3.  Añadir división vertical.
4.  Añadir división horizontal.
5.  Añadir ventanas.
6.  Añadir entrada.
7.  Añadir coronación.
8.  Crear versión limpia.
9.  Crear versión usada.
10. Crear versión reparada.
11. Crear versión envejecida.
12. Comparar a 5 m, 15 m y 40 m.
13. Eliminar detalles que no sobrevivan a distancia.
14. Mantener sólo los que produzcan lectura.

------------------------------------------------------------------------

# 7. BIBLIOTECA 04 — EDIFICIOS

## Objetivo

Ensamblar fachadas, laterales, traseras y techos en edificios completos.

## Tipos

### Vivienda

Debe contener:

- acceso;
- ventanas;
- variación de plantas;
- posible comercio inferior;
- techo;
- chimenea cuando corresponda.

### Tenement

Debe tener:

- alta densidad;
- repetición;
- poca ornamentación;
- variación por reparación;
- patios o callejón cuando corresponda.

### Comercio

Debe tener:

- entrada reconocible;
- zona de exposición;
- letrero;
- planta baja distinta;
- almacenamiento lógico.

### Taller

Debe mostrar:

- acceso de carga;
- puertas grandes;
- metal;
- ventilación;
- herramientas;
- residuos de actividad.

### Almacén

Debe mostrar:

- volumen;
- carga;
- puertas grandes;
- pocas ventanas;
- estructura robusta.

### Institucional

Debe tener:

- entrada monumental;
- proporción mayor;
- repetición más ordenada;
- ornamentación controlada.

------------------------------------------------------------------------

# 8. BIBLIOTECA 05 — VENTANAS

Las ventanas son uno de los elementos que más rápido revelan repetición
procedural.

Crear familias:

- pequeña;
- vertical;
- doble;
- alta;
- industrial;
- sótano;
- comercio;
- institucional.

Cada familia debe tener:

- marco;
- vidrio;
- profundidad;
- alféizar;
- posible contraventana;
- variación de desgaste.

## Iluminación

No iluminar todas las ventanas.

Crear estados:

- apagada;
- cálida;
- tenue;
- irregular;
- parcialmente bloqueada.

La distribución debe ser controlada.

------------------------------------------------------------------------

# 9. BIBLIOTECA 06 — PUERTAS

Crear:

- residencial;
- comercial;
- servicio;
- industrial;
- institucional;
- sótano.

Variaciones:

- madera;
- metal;
- madera reforzada;
- pintada;
- reparada;
- desgastada.

Regla:

La puerta debe corresponder a la escala y función del edificio.

------------------------------------------------------------------------

# 10. BIBLIOTECA 07 — TEJADOS Y SKYLINE

El skyline es una biblioteca independiente.

Crear:

- tejado bajo;
- tejado alto;
- plano;
- inclinado;
- industrial;
- torre;
- chimenea;
- estructuras secundarias.

La composición debe evitar que todas las alturas sean uniformes.

## Regla de ritmo

En cada grupo de edificios:

- mayoría = alturas medias;
- minoría = bajos;
- pocos = altos;
- muy pocos = landmarks.

No crear una fila de edificios altos igualmente espaciados.

------------------------------------------------------------------------

# 11. BIBLIOTECA 08 — BALCONES Y ELEMENTOS SALIENTES

Crear familias:

- madera;
- metal;
- mixto;
- estrecho;
- profundo;
- industrial;
- ornamental.

Cada balcón debe tener:

- soporte;
- barandilla;
- acceso;
- relación estructural con fachada.

No poner balcones flotantes sólo para decoración.

------------------------------------------------------------------------

# 12. BIBLIOTECA 09 — ORNAMENTACIÓN

La ornamentación debe representar clase, función y época.

Escala:

``` text
0 = ninguna
1 = mínima
2 = moderada
3 = alta
4 = monumental
```

La mayoría de edificios no debe estar en 3–4.

El contraste necesita zonas sencillas.

------------------------------------------------------------------------

# 13. BIBLIOTECA 10 — MATERIALES PICTÓRICOS

## Principio

No buscar “textura fotográfica”.

Buscar:

- masas de color;
- pinceladas;
- variación manual;
- desgaste dirigido;
- bordes;
- manchas;
- temperatura.

Fortiche ha explicado que su estética combina 3D con tratamiento pintado
y una imperfección deliberadamente humana. El objetivo para Mistborn
será conseguir una versión propia de ese principio, no copiar una
textura concreta.

## Capas

### Base

Color dominante.

### Variación

Cambios amplios y suaves.

### Pincel

Dirección visible.

### Desgaste

En puntos lógicos.

### Contacto

Suciedad donde objetos tocan.

### Edad

Variación por exposición.

------------------------------------------------------------------------

# 14. BIBLIOTECA 11 — BRUSH / PINCEL

Crear una biblioteca de pinceles conceptuales:

- seco;
- húmedo;
- áspero;
- pequeño;
- ancho;
- mancha;
- raspado;
- borde.

Cada pincel debe tener una función.

No usar un único ruido para toda la ciudad.

------------------------------------------------------------------------

# 15. BIBLIOTECA 12 — DECALS

Categorías:

- grieta;
- reparación;
- suciedad;
- humedad;
- hollín;
- pintura;
- cartel;
- metal;
- desgaste;
- parche.

Los decals deben seguir superficies y gravedad.

Ejemplo:

La humedad aparece:

- cerca de desagües;
- bajo canalones;
- en zonas bajas.

No aleatoriamente en el centro de una pared.

------------------------------------------------------------------------

# 16. BIBLIOTECA 13 — PAVIMENTO

Crear:

- calle principal;
- calle secundaria;
- callejón;
- acera;
- zona industrial;
- patio.

Variaciones:

- adoquín;
- piedra;
- reparación;
- parche;
- desgaste central;
- bordes rotos.

La calle debe indicar flujo.

------------------------------------------------------------------------

# 17. BIBLIOTECA 14 — ALCANTARILLADO

Crear:

- tapa;
- rejilla;
- canal;
- registro;
- desagüe;
- salida;
- mantenimiento.

Distribución basada en lógica urbana.

Las tapas no deben ser objetivos Allománticos automáticamente.

------------------------------------------------------------------------

# 18. BIBLIOTECA 15 — FAROLAS

Cada farola debe tener:

- base;
- poste;
- soporte;
- luminaria;
- fuente de luz;
- colisión;
- posible superficie de apoyo;
- clasificación Allomántica.

Crear 3–5 familias visuales y variantes menores.

Las farolas son simultáneamente:

- infraestructura;
- composición;
- escala;
- iluminación;
- navegación;
- posible traversal.

------------------------------------------------------------------------

# 19. BIBLIOTECA 16 — INFRAESTRUCTURA

Incluir:

- tuberías;
- canalones;
- soportes;
- cables;
- rejas;
- pasarelas;
- escaleras;
- estructuras de mantenimiento.

Regla:

La infraestructura debe parecer instalada por necesidad.

Debe existir una relación causal:

``` text
edificio → servicio → infraestructura
```

------------------------------------------------------------------------

# 20. BIBLIOTECA 17 — PROPS RESIDENCIALES

Crear grupos:

### Cocina

- recipientes;
- utensilios;
- cajas.

### Trabajo

- herramientas;
- piezas;
- materiales.

### Vida diaria

- muebles visibles;
- ropa;
- pequeños objetos.

### Almacenamiento

- cajas;
- barriles;
- sacos.

Cada grupo debe tener variantes de estado.

------------------------------------------------------------------------

# 21. BIBLIOTECA 18 — PROPS COMERCIALES

Crear:

- carteles;
- mostradores;
- cajas;
- mercancía;
- herramientas;
- iluminación;
- entradas;
- toldos.

El comercio debe poder identificarse desde lejos por silueta y color.

------------------------------------------------------------------------

# 22. BIBLIOTECA 19 — PROPS INDUSTRIALES

Crear:

- maquinaria;
- cadenas;
- soportes;
- depósitos;
- herramientas;
- estructuras;
- piezas;
- residuos.

Debe comunicar actividad aunque el jugador no entre.

------------------------------------------------------------------------

# 23. BIBLIOTECA 20 — LETREROS Y ESCRITURA

Crear un lenguaje gráfico propio de Luthadel.

Debe definir:

- proporción;
- tipografía;
- materiales;
- desgaste;
- colocación;
- jerarquía.

No copiar tipografías o logos de Arcane.

Los letreros deben reforzar:

- comercio;
- clase;
- zona;
- función.

------------------------------------------------------------------------

# 24. BIBLIOTECA 21 — DESGASTE E HISTORIA

Crear perfiles:

### Nuevo

Poco desgaste.

### Usado

Desgaste normal.

### Viejo

Reparaciones.

### Deteriorado

Múltiples reparaciones.

### Industrial

Hollín, abrasión, metal.

### Húmedo

Manchas, oscurecimiento.

### Abandonado

Polvo, suciedad, deterioro.

El desgaste no debe ser uniforme.

------------------------------------------------------------------------

# 25. BIBLIOTECA 22 — CLASE SOCIAL

Cada edificio debe recibir:

- clase;
- riqueza;
- mantenimiento;
- densidad;
- ornamentación.

Esto controla automáticamente:

- materiales;
- tamaño;
- ventanas;
- puertas;
- balcones;
- iluminación;
- props.

La ciudad debe poder “contar” desigualdad sin texto.

------------------------------------------------------------------------

# 26. BIBLIOTECA 23 — ILUMINACIÓN

Separar:

- luz global;
- luz de luna;
- farolas;
- ventanas;
- comercios;
- landmarks;
- efectos.

No usar iluminación como pintura uniforme.

## Jerarquía

1.  lectura del espacio;
2.  navegación;
3.  composición;
4.  atmósfera;
5.  realismo.

------------------------------------------------------------------------

# 27. BIBLIOTECA 24 — COLOR SCRIPT

Cada zona recibe:

- color dominante;
- color secundario;
- acento;
- sombra;
- luz.

No asignar colores arbitrarios por edificio.

El color debe funcionar a escala de barrio.

------------------------------------------------------------------------

# 28. BIBLIOTECA 25 — ATMÓSFERA

La ceniza se elimina como sistema de gameplay/partículas visible por
decisión del proyecto.

La atmósfera de Luthadel se conseguirá mediante:

- iluminación;
- cielo;
- niebla cuando proceda;
- humo localizado si posteriormente se decide necesario;
- siluetas;
- color;
- profundidad;
- ventanas;
- materiales.

No usar una capa de partículas constante para “hacer que parezca
Mistborn”.

------------------------------------------------------------------------

# 29. BIBLIOTECA 26 — LANDMARKS

Crear categorías:

- skyline;
- torre;
- edificio industrial;
- estructura monumental;
- plaza;
- puente;
- edificio singular.

Cada landmark debe ser:

- reconocible;
- visible desde determinados puntos;
- único;
- útil para orientación.

------------------------------------------------------------------------

# 30. BIBLIOTECA 27 — ALLomantic TRAVERSAL

Ésta es específica de Mistborn.

Cada posible anchor recibe:

``` text
anchor_type
mass_class
anchored
standable
steel_enabled
iron_enabled
priority
visibility
safe_landing
```

No todo metal es traversal.

Crear tres niveles:

### Ambient

No objetivo prioritario.

### Usable

Seleccionable si corresponde.

### Traversal

Diseñado para movimiento.

Esto protege Allomantic Sight de saturación.

------------------------------------------------------------------------

# 31. BIBLIOTECA 28 — METAL URBANO

Categorías:

- estructural;
- decorativo;
- utilitario;
- móvil;
- pesado;
- traversal.

El sistema de targeting debe decidir utilidad; la ciudad sólo
proporciona objetos plausibles.

Las monedas siguen siendo objetos de prioridad mínima cuando compiten
con objetivos útiles.

------------------------------------------------------------------------

# 32. BIBLIOTECA 29 — VENTANAS CON INTERIOR FALSO

No crear interiores completos.

Usar:

- plano profundo;
- marco;
- habitación sugerida;
- sombra;
- silueta;
- luz.

Variar:

- profundidad;
- color;
- ocupación;
- cortinas;
- estado.

La ilusión debe sobrevivir a la distancia de cámara real.

------------------------------------------------------------------------

# 33. BIBLIOTECA 30 — COMPOSICIÓN

Cada calle debe tener:

### Entrada

Algo que introduce el espacio.

### Desarrollo

Repetición controlada.

### Punto focal

Algo que atrae la mirada.

### Salida

Una vista o conexión.

Evitar corredores visualmente planos.

------------------------------------------------------------------------

# 34. BIBLIOTECA 31 — CALLEJONES

Cada callejón debe tener una razón:

- servicio;
- conexión;
- carga;
- mantenimiento;
- residencia;
- escape;
- traversal.

Crear:

- estrecho;
- medio;
- profundo;
- escalonado;
- cubierto;
- industrial.

------------------------------------------------------------------------

# 35. BIBLIOTECA 32 — MANZANAS

Cada manzana se genera primero como masa urbana.

Después:

1.  perímetro;
2.  esquinas;
3.  edificios principales;
4.  secundarios;
5.  patios;
6.  accesos;
7.  infraestructura;
8.  props;
9.  iluminación;
10. anchors;
11. validación.

Nunca generar edificio por edificio sin considerar la manzana completa.

------------------------------------------------------------------------

# 36. BIBLIOTECA 33 — CALLES

Cada calle tiene:

- ancho;
- función;
- jerarquía;
- superficie;
- iluminación;
- edificios compatibles;
- props;
- landmarks visibles.

Las calles principales necesitan más espacio visual.

Los callejones necesitan mayor densidad.

------------------------------------------------------------------------

# 37. BIBLIOTECA 34 — REFERENCIAS Y CONCEPT ART

Para cada familia:

1.  recopilar referencias;
2.  identificar rasgos;
3.  separar referencias históricas de referencias estilísticas;
4.  dibujar exploraciones;
5.  elegir dirección;
6.  crear hoja de diseño;
7.  traducir a módulo;
8.  validar en engine.

La referencia no debe convertirse en collage sin criterio.

------------------------------------------------------------------------

# 38. BIBLIOTECA 35 — HOJA DE DISEÑO DE ASSET

Cada asset importante tendrá:

``` text
ID
NOMBRE
FAMILIA
DISTRITO
FUNCIÓN
ESCALA
MATERIALES
COMPATIBILIDADES
INCOMPATIBILIDADES
VARIANTES
DESGASTE
COLISIÓN
ALLOMANCIA
COSTE
LOD
REFERENCIAS
ESTADO
```

Estados:

``` text
CONCEPT
BLOCKOUT
APPROVED
MODEL
TEXTURE
ENGINE
VALIDATED
FROZEN
```

------------------------------------------------------------------------

# 39. BIBLIOTECA 36 — VALIDACIÓN VISUAL

Cada asset se revisa:

### Silueta

¿Funciona en negro?

### Valor

¿Se entiende sin color?

### Color

¿Pertenece al distrito?

### Material

¿Se entiende de qué está hecho?

### Escala

¿Parece humano?

### Repetición

¿Se detecta demasiado pronto?

### Historia

¿Parece que pertenece al mundo?

### Gameplay

¿Molesta o ayuda?

------------------------------------------------------------------------

# 40. BIBLIOTECA 37 — VALIDACIÓN PROCEDURAL

El generador debe impedir:

- ventanas flotantes;
- puertas sin suelo;
- balcones sin soporte;
- tuberías atravesando paredes sin razón;
- tejados incompatibles;
- colisiones invisibles absurdas;
- anchors inaccesibles;
- objetos Allománticos detrás de paredes sin propósito;
- repetición excesiva;
- edificios idénticos consecutivos.

------------------------------------------------------------------------

# 41. BIBLIOTECA 38 — PERFORMANCE

Objetivo: gran riqueza visual con bajo coste.

Reglas:

- compartir meshes;
- compartir materiales;
- instanciar repetición;
- limitar nodos;
- evitar físicas innecesarias;
- evitar scripts por objeto decorativo;
- agrupar decoración;
- reducir colisiones;
- usar LOD;
- limitar Targetables;
- limitar luces dinámicas.

En hardware modesto, el detalle debe estar principalmente en:

- composición;
- textura;
- silueta;
- iluminación;
- repetición inteligente;

y no en miles de objetos independientes.

------------------------------------------------------------------------

# 42. BIBLIOTECA 39 — LOD ARTÍSTICO

No limitarse a reducir polígonos.

### LOD 0

Detalle completo.

### LOD 1

Reduce geometría secundaria.

### LOD 2

Mantiene silueta.

### LOD 3

Masa + material.

### LOD 4

Silueta/impresión lejana.

La transición debe conservar identidad.

------------------------------------------------------------------------

# 43. BIBLIOTECA 40 — DISTRIBUCIÓN URBANA

La ciudad se construye de arriba abajo:

``` text
REGIÓN
  ↓
DISTRITO
  ↓
BARRIO
  ↓
MANZANA
  ↓
EDIFICIO
  ↓
FACHADA
  ↓
MÓDULO
  ↓
PROP
```

Cada nivel hereda restricciones del anterior.

------------------------------------------------------------------------

# 44. PROCEDIMIENTO COMPLETO PARA CREAR UNA CASA

## Fase 1 — Referencia

Crear:

- frente;
- lateral;
- trasera;
- techo;
- planta aproximada;
- silueta.

## Fase 2 — Masa

Construir únicamente:

- volumen;
- altura;
- ancho;
- profundidad;
- techo.

## Fase 3 — División

Añadir:

- plantas;
- huecos;
- entrada;
- coronación.

## Fase 4 — Identidad

Añadir:

- balcón;
- cornisa;
- materiales;
- color.

## Fase 5 — Historia

Añadir:

- reparación;
- desgaste;
- tubería;
- cartel;
- elementos de uso.

## Fase 6 — Función

Añadir:

- colisión;
- puertas;
- escalabilidad;
- anchors donde corresponda.

## Fase 7 — Validación

Probar:

- pie;
- cámara;
- tejado;
- Allomancia;
- iluminación;
- distancia.

------------------------------------------------------------------------

# 45. PROCEDIMIENTO COMPLETO PARA CREAR UN EDIFICIO GRANDE

1.  Definir función.
2.  Definir clase.
3.  Definir altura.
4.  Definir silueta.
5.  Definir masa.
6.  Definir acceso.
7.  Definir fachada.
8.  Definir laterales.
9.  Definir trasera.
10. Definir techo.
11. Definir materiales.
12. Definir ventanas.
13. Definir infraestructura.
14. Definir iluminación.
15. Definir anchors.
16. Crear variantes.
17. Integrar en manzana.
18. Verificar skyline.
19. Verificar rendimiento.
20. Congelar.

------------------------------------------------------------------------

# 46. PROCEDIMIENTO COMPLETO PARA UNA MANZANA

1.  Determinar función urbana.
2.  Dibujar perímetro.
3.  Determinar esquinas.
4.  Elegir edificios principales.
5.  Añadir edificios secundarios.
6.  Definir alturas.
7.  Definir patio.
8.  Definir accesos.
9.  Definir callejón.
10. Añadir infraestructura.
11. Añadir pavimento.
12. Añadir props.
13. Añadir iluminación.
14. Añadir landmarks visibles.
15. Añadir anchors.
16. Revisar Allomantic Sight.
17. Revisar navegación.
18. Revisar composición.
19. Revisar repetición.
20. Optimizar.

------------------------------------------------------------------------

# 47. PROCEDIMIENTO COMPLETO PARA UNA CALLE

1.  Definir jerarquía.
2.  Definir ancho.
3.  Definir dirección.
4.  Definir edificios de ambos lados.
5.  Crear ritmo de alturas.
6.  Crear ritmo de entradas.
7.  Crear puntos focales.
8.  Colocar infraestructura.
9.  Colocar iluminación.
10. Colocar props.
11. Crear vistas lejanas.
12. Crear rutas de escape.
13. Crear oportunidades Allománticas.
14. Validar desde ambos extremos.
15. Validar de noche.
16. Validar en movimiento.
17. Congelar.

------------------------------------------------------------------------

# 48. SISTEMA DE ITERACIÓN

La investigación de Arcane muestra que un diseño puede pasar por
numerosas iteraciones. Para Mistborn se establece:

``` text
IDEA
→ EXPLORACIÓN
→ SELECCIÓN
→ REFINAMIENTO
→ BLOCKOUT
→ IMPLEMENTACIÓN
→ PRUEBA
→ CORRECCIÓN
→ APROBACIÓN
```

No se considera fracaso rehacer un diseño.

La regla es:

> **Preservar la intención, no necesariamente el primer dibujo.**

------------------------------------------------------------------------

# 49. QUÉ DEBEMOS APRENDER DE ARCANE Y QUÉ NO

## SÍ

- pipeline híbrido;
- diseño gráfico;
- composición;
- pintura;
- imperfección;
- arquitectura con identidad;
- color por mundo;
- entornos narrativos;
- iteración;
- 2D/3D cuando aporte;
- atención al detalle significativo.

## NO

- copiar edificios;
- copiar personajes;
- copiar símbolos;
- copiar tipografías;
- copiar composiciones concretas;
- copiar texturas;
- convertir Luthadel en Piltover;
- convertir Luthadel en Zaun;
- usar “Arcane” como sustituto de dirección artística.

Luthadel debe ser:

> **Mistborn primero; inspiración de pipeline segundo.**

------------------------------------------------------------------------

# 50. REGLA DE IDENTIDAD DE LUTHADEL

Luthadel debe tener su propio lenguaje.

La identidad debe surgir de:

- oscuridad;
- ceniza como contexto histórico aunque no usemos partículas constantes;
- piedra;
- ladrillo;
- madera;
- metal;
- humo/atmósfera cuando corresponda;
- arquitectura de control;
- desigualdad;
- monumentalidad noble;
- densidad obrera;
- infraestructura funcional;
- desgaste;
- iluminación nocturna;
- cielo;
- escala urbana.

La eliminación de la partícula de ceniza **no elimina la identidad de
Luthadel**.

La identidad debe sobrevivir sin ella.

------------------------------------------------------------------------

# 51. MATRIZ DE PRODUCCIÓN DE LUTHADEL

Antes de construir el mapa final:

| Sistema        | Diseño | Arte | Código   | Validación |
|----------------|--------|------|----------|------------|
| Fachadas       | ✓      | ✓    | ✓        | ✓          |
| Edificios      | ✓      | ✓    | ✓        | ✓          |
| Tejados        | ✓      | ✓    | ✓        | ✓          |
| Ventanas       | ✓      | ✓    | opcional | ✓          |
| Puertas        | ✓      | ✓    | opcional | ✓          |
| Materiales     | ✓      | ✓    | ✓        | ✓          |
| Decals         | ✓      | ✓    | ✓        | ✓          |
| Calles         | ✓      | ✓    | ✓        | ✓          |
| Callejones     | ✓      | ✓    | ✓        | ✓          |
| Alcantarillado | ✓      | ✓    | ✓        | ✓          |
| Farolas        | ✓      | ✓    | ✓        | ✓          |
| Props          | ✓      | ✓    | opcional | ✓          |
| Landmarks      | ✓      | ✓    | ✓        | ✓          |
| Allomancy      | ✓      | ✓    | ✓        | ✓          |
| Iluminación    | ✓      | ✓    | ✓        | ✓          |
| LOD            | ✓      | ✓    | ✓        | ✓          |

------------------------------------------------------------------------

# 52. ORDEN DE IMPLEMENTACIÓN REAL

No intentar construir las 40 bibliotecas simultáneamente.

## Pase A — Identidad

1.  Dirección artística.
2.  Gramática.
3.  Materiales.
4.  Color.
5.  Silueta.

## Pase B — Arquitectura

6.  Fachadas.
7.  Ventanas.
8.  Puertas.
9.  Tejados.
10. Balcones.
11. Ornamentación.

## Pase C — Ciudad

12. Calles.
13. Manzanas.
14. Callejones.
15. Infraestructura.
16. Alcantarillado.

## Pase D — Vida

17. Props.
18. Comercio.
19. Industria.
20. Letreros.
21. Ventanas interiores.

## Pase E — Mistborn

22. Metal.
23. Anchors.
24. Traversal.
25. Allomantic Sight.

## Pase F — Cinemática

26. Iluminación.
27. Color script.
28. landmarks.
29. composición.

## Pase G — Optimización

30. LOD.
31. instancing.
32. materiales.
33. colisiones.
34. Targetables.

## Pase H — QA

35. canon.
36. arte.
37. gameplay.
38. performance.
39. repetición.
40. limpieza.

------------------------------------------------------------------------

# 53. CRITERIO FINAL DE APROBACIÓN

Un edificio sólo se aprueba si:

- pertenece visualmente a Luthadel;
- tiene una función clara;
- tiene una silueta reconocible;
- no parece un prefab genérico;
- no rompe la manzana;
- no rompe el skyline;
- no rompe Allomancia;
- no genera objetivos falsos;
- no introduce coste innecesario;
- tiene variación suficiente;
- sigue las reglas de su clase;
- funciona a distancia;
- funciona cerca;
- funciona de noche;
- funciona durante traversal.

Una manzana sólo se aprueba si:

- parece un fragmento de una ciudad real;
- tiene circulación lógica;
- tiene jerarquía;
- tiene profundidad;
- tiene puntos focales;
- tiene rutas verticales;
- tiene vida;
- tiene infraestructura;
- no está saturada;
- no está vacía.

Una ciudad sólo se aprueba si:

> **el jugador deja de pensar en el generador y empieza a creer en el
> lugar.**

------------------------------------------------------------------------

# 54. FUENTES DE INVESTIGACIÓN

## Fuentes primarias / oficiales

### Fortiche — The Art and Making of Arcane

Fortiche describe el artbook oficial como una recopilación de archivos
de ambas temporadas, incluyendo conceptos tempranos, diseños
preliminares y el desarrollo de su estética 3D con tratamiento pintado a
mano.

https://forticheprod.com/blog/the-art-and-making-of-arcane-artbook-arcane/

### Fortiche — inspiración visual de Zaun

Documenta explícitamente la utilización de referencias históricas,
incluyendo Alphonse Mucha, Art Nouveau y la diferenciación visual de
Piltover y Zaun.

https://forticheprod.com/blog/arcane-in-paris-the-creative-inspiration-behind-zaun/

### Netflix Tudum — Making Arcane Season 2

Fuente fundamental para el proceso de diseño, iteración, environments,
producción y colaboración.

https://www.netflix.com/tudum/features/arcane-season-two-behind-the-scenes

### Fortiche — Arcane Season 2

Muestra la separación del pipeline en storyboard, background,
compositing, design, layout, CFX, crowd y FX 2D/3D.

https://forticheprod.com/portfolio/arcane-season-2/

### Fortiche FAQ

Explica la idea de “Fortiche Touch” y la filosofía de imperfección
humana.

https://forticheprod.com/faq/

### Riot Games — Fortiche

Documenta la relación entre Riot y Fortiche y el carácter híbrido 2D/3D
de Fortiche.

https://www.riotgames.com/

## Fuentes secundarias de entrevistas

### SyncSketch — entrevista con Alexis Wanneroy

Útil para entender el proceso de visual development, referencias,
animación keyframe y uso de efectos 2D sobre CG.

https://blog.syncsketch.com/creator-stories/arcane-fortiche/

### VFX Voice — Fortiche Season 2

Describe la necesidad de considerar desde concepto cómo se combinarán
las técnicas 2D y 3D y el uso de FX estilizados.

https://www.vfxvoice.com/riot-games-and-fortiche-get-revolutionary-with-arcane-season-2/

### Melcher Media — The Art and Making of Arcane

Descripción del libro oficial y del enfoque de worldbuilding.

https://melcher.com/book/the-art-and-making-of-arcane/

------------------------------------------------------------------------

# 55. NOTA FINAL DE DIRECCIÓN

La lección más importante de Arcane no es:

> “usa texturas pintadas”.

Tampoco es:

> “usa cel shading”.

Ni:

> “haz edificios estilo steampunk”.

La lección es mucho más profunda:

> **cada decisión visual pertenece a una cadena de decisiones
> anteriores.**

Un edificio funciona porque su forma pertenece a su distrito.

Su distrito funciona porque tiene una identidad.

La identidad funciona porque deriva de una historia.

La historia funciona porque arquitectura, color, material, iluminación y
composición la refuerzan.

Y el resultado funciona porque el arte y el espacio jugable se diseñan
juntos.

Ése será el principio rector de Luthadel.

# 56. PROTOCOLOS DE PRODUCCIÓN DETALLADOS POR BIBLIOTECA

Esta sección es el procedimiento operativo. Cada biblioteca se debe
construir siguiendo su contrato específico y después validar dentro de
la ciudad.

## 56.1 — Dirección artística y reglas superiores

**Procedimiento específico:** Define la identidad antes de modelar.
Crear una hoja de intención con 5–8 palabras visuales, 3–5 formas
dominantes, 3–5 materiales base, una escala de contraste y una lista
explícita de cosas prohibidas. Probar la dirección con tres thumbnails:
calle, fachada y skyline. Si los tres parecen pertenecer a mundos
distintos, no continuar. Aprobar primero la silueta y el valor, después
el color y finalmente la superficie.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.2 — Gramática arquitectónica

**Procedimiento específico:** Convertir referencias en reglas
combinatorias. Para cada familia registrar qué módulos pueden aparecer
arriba, abajo, en esquina y en transición. Crear un pequeño grafo de
compatibilidad: base→cuerpo→coronación→techo. Probar 20 combinaciones
manuales antes de automatizar. El generador debe rechazar combinaciones
ilegales en vez de corregirlas visualmente después.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.3 — Biblioteca de fachadas

**Procedimiento específico:** Construir primero una fachada maestra de
cada familia. Bloquear ancho, altura de planta, ritmo de vanos y
cornisa. Duplicar y producir variantes por cambio de proporción,
reparación y accesorios, no sólo por textura. Crear pruebas de silueta a
10, 25 y 50 metros. Eliminar detalles que no cambien lectura. Guardar
frente, esquina, transición y remate como piezas independientes cuando
el nivel lo permita.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.4 — Biblioteca de edificios

**Procedimiento específico:** Construir cada edificio desde un contrato:
función, clase social, altura, ocupación y relación con la calle.
Separar estructura primaria de piel. Crear variantes de planta baja,
cuerpo y cubierta. Probar el edificio en una manzana completa antes de
aprobarlo individualmente, porque un asset atractivo aislado puede
producir una manzana artificial.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.5 — Biblioteca de ventanas

**Procedimiento específico:** Definir módulo de hueco, profundidad,
marco, vidrio y estado de iluminación. Crear familias por función y no
por capricho visual. Probar repetición en una fachada de 20 ventanas:
debe existir ritmo sin patrón obvio. Las ventanas interiores falsas
deben tener profundidad y sombra suficientes para no parecer pegatinas.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.6 — Biblioteca de puertas

**Procedimiento específico:** Partir de función: residencial, comercio,
servicio, industria e institucional. Modelar umbral, marco y profundidad
antes de decoración. Crear estados nuevo/usado/reparado. Validar que la
puerta tenga relación con la escala humana y con la planta baja.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.7 — Tejados y skyline

**Procedimiento específico:** Construir un catálogo de perfiles antes de
decorar. Cada perfil debe funcionar en silueta negra. Definir reglas de
altura por barrio y evitar repeticiones periódicas. Reservar perfiles
únicos para landmarks. Validar el skyline desde las rutas Allománticas y
desde las entradas principales del barrio.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.8 — Balcones y elementos salientes

**Procedimiento específico:** Crear un sistema estructural: soporte,
plataforma, barandilla y acceso. Ningún balcón debe flotar ni atravesar
una ventana incompatible. Variar profundidad y soporte según clase
social. Probar además su función como cobertura visual, punto de salto y
posible superficie física.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.9 — Ornamentación

**Procedimiento específico:** Definir una escala 0–4 de ornamentación y
asignarla por clase, función y zona. Crear motivos abstractos propios de
Luthadel, evitando copiar Arcane. La ornamentación debe concentrarse en
entradas, coronaciones y edificios especiales, dejando áreas tranquilas
para contraste.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.10 — Materiales pictóricos

**Procedimiento específico:** Construir materiales por capas: base,
variación cromática, pincelada, desgaste, contacto y edad. Las
variaciones deben tener dirección y escala artística; no usar únicamente
ruido procedural. Crear una prueba de material sobre una pared grande y
otra pequeña para comprobar que la pincelada no se vuelve una textura
repetitiva.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.11 — Biblioteca de pinceles

**Procedimiento específico:** Clasificar pinceles por función: masa,
transición, borde, desgaste, raspado y mancha. Crear muestras en escala
1:1 y no aplicarlos directamente a assets finales. Definir qué pinceles
pertenecen a cada material para mantener una firma coherente.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.12 — Decals

**Procedimiento específico:** Crear decals orientados por causa: humedad
bajo canalones, hollín cerca de industria, abrasión en zonas de contacto
y reparaciones alrededor de daños. Cada decal necesita escala mínima,
máxima, orientación y materiales compatibles. Prohibir distribución
uniforme o aleatoria sin máscara de causa.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.13 — Pavimento

**Procedimiento específico:** Construir primero la estructura del
pavimento: calzada, bordillo, acera y drenaje. Después crear variantes
de reparación y desgaste según flujo. El centro de una calle principal
debe mostrar historia de tránsito; un callejón puede mostrar
mantenimiento desigual.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.14 — Alcantarillado

**Procedimiento específico:** Modelar la red lógica antes de colocar
tapas. Definir puntos de drenaje, pendientes, registros y mantenimiento.
Crear varias familias de tapa y rejilla. Sólo algunas piezas pueden
convertirse en Targetables y nunca por el mero hecho de ser metálicas.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.15 — Farolas

**Procedimiento específico:** Crear 3–5 familias con una gramática
común. Modelar base, poste, soporte y luminaria. Definir colisión y
comportamiento de apoyo independientemente de la apariencia. Asignar
intensidad y temperatura de luz por zona. Probar lectura durante sprint,
caída y Allomancia.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.16 — Infraestructura

**Procedimiento específico:** Construir infraestructura desde una causa:
electricidad, agua, drenaje, carga, mantenimiento o estructura. Los
elementos deben conectarse a edificios o a la red urbana. Crear puntos
de anclaje, soportes y uniones para evitar el aspecto de decoración
flotante.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.17 — Props residenciales

**Procedimiento específico:** Crear kits por habitación sugerida:
cocina, trabajo, almacenamiento y descanso. No llenar las fachadas.
Seleccionar pocos objetos grandes y varios pequeños con jerarquía. Los
props visibles deben explicar ocupación y clase social.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.18 — Props comerciales

**Procedimiento específico:** Definir la función del comercio antes del
inventario. Un taller, una taberna y una tienda no comparten el mismo
lenguaje de objetos. Crear siluetas de escaparate, almacenamiento y
señalización. Desde el otro extremo de la calle debe poder inferirse la
función.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.19 — Props industriales

**Procedimiento específico:** Construir maquinaria como familias:
soporte, depósito, herramienta, transporte y residuo. Repetir módulos
pero variar estados. Las piezas grandes deben contribuir al skyline y a
la navegación, no ser sólo clutter.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.20 — Letreros y escritura

**Procedimiento específico:** Crear un sistema gráfico original:
jerarquía, proporciones, soporte y desgaste. Separar señalización
funcional de decoración. Los letreros importantes deben ser legibles
desde la distancia de gameplay; los secundarios pueden ser textura
pictórica.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.21 — Desgaste e historia

**Procedimiento específico:** Usar perfiles de desgaste vinculados a
exposición y uso. Crear máscaras por altura, orientación, contacto,
humedad y actividad. Combinar desgaste geométrico mínimo con material y
decal. Nunca aplicar una capa de suciedad uniforme a toda la ciudad.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.22 — Clase social

**Procedimiento específico:** Definir clase como un conjunto de
restricciones: tamaño, mantenimiento, material, ornamentación, densidad,
iluminación y acceso. Crear ejemplos extremos primero y después una zona
intermedia. Validar que la diferencia se perciba sin necesidad de texto.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.23 — Iluminación

**Procedimiento específico:** Separar iluminación global, local y
narrativa. Construir primero legibilidad y navegación, luego atmósfera.
Las ventanas y farolas deben crear agrupaciones, no una cuadrícula
uniforme. Revisar el mismo barrio desde calle, azotea y distancia.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.24 — Color script

**Procedimiento específico:** Crear una paleta por distrito con
dominante, secundario, acento y rango de sombra. El color debe existir a
escala de plano general antes de asignarse a cada asset. Usar el color
para separar funciones y emociones sin convertir la ciudad en zonas
monocromáticas.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.25 — Atmósfera

**Procedimiento específico:** Eliminar la ceniza como capa constante del
proyecto. Sustituir la sensación ambiental con profundidad, cielo, luz,
niebla selectiva y materiales. Si se añade humo, debe tener origen
espacial: chimenea, industria, incendio o actividad. Nunca usar una
niebla uniforme como sustituto de dirección artística.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.26 — Landmarks

**Procedimiento específico:** Definir landmarks por función de
orientación. Cada uno necesita silueta única, ubicación estratégica y
vistas previstas. Crear una jerarquía de landmark principal, secundario
y local. Validar que el jugador pueda triangular su posición usando
varios.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.27 — Allomantic traversal

**Procedimiento específico:** Clasificar anchors por utilidad y
contexto. Diseñar rutas donde Steel/Iron sean consecuencia natural de la
arquitectura. Cada anchor debe comprobar accesibilidad, dirección, masa
percibida y riesgo. Allomantic Sight sólo debe mostrar lo que el jugador
puede usar realmente.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.28 — Metal urbano

**Procedimiento específico:** Inventariar metal por causa: estructura,
herramienta, infraestructura, decoración y objeto móvil. Definir masa y
anclaje por clase. El metal ambiental no debe inundar el targeting. Las
monedas mantienen prioridad mínima frente a objetivos de traversal.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.29 — Ventanas con interior falso

**Procedimiento específico:** Construir una caja visual mínima: marco,
profundidad, plano trasero, sombra y luz. Crear estados ocupados/vacíos
y variaciones de cortina. Testear desde la distancia real de cámara; si
se ve el truco, añadir profundidad o reducir detalle.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.30 — Composición

**Procedimiento específico:** Cada calle necesita entrada, desarrollo,
foco y salida. Crear líneas de visión intencionales. Usar arquitectura
alta para cerrar vistas cuando convenga y abrirlas cerca de landmarks.
Comprobar la composición en movimiento, no sólo en capturas estáticas.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.31 — Callejones

**Procedimiento específico:** Asignar función a cada callejón: servicio,
conexión, carga, mantenimiento, residencia o escape. Variar ancho,
cobertura y altura. Los callejones deben ser navegables y tener puntos
de decisión, no ser pasillos vacíos.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.32 — Manzanas

**Procedimiento específico:** Construir la manzana como una composición
única. Definir esquinas, edificios dominantes, secundarios, patio y
callejón antes de props. Revisar cuatro fachadas desde fuera y el
interior desde azoteas. Evitar cuatro caras idénticas de una misma caja.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.33 — Calles

**Procedimiento específico:** Definir jerarquía, ancho, flujo y vistas.
La calle principal debe tener respiración y landmarks; la secundaria
debe distribuir; el callejón debe comprimir. El mobiliario y la
iluminación deben reforzar esa jerarquía.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.34 — Referencias y concept art

**Procedimiento específico:** Crear primero moodboard, luego análisis de
formas y finalmente concept art original. Separar referencia histórica,
referencia material, referencia arquitectónica y referencia de
composición. El concept aprobado debe incluir anotaciones para modelado,
textura, iluminación y gameplay.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.35 — Hoja de diseño de asset

**Procedimiento específico:** Usar una ficha obligatoria con ID,
familia, función, escala, materiales, compatibilidades, variantes,
colisión, Allomancia, LOD y estado. Un asset sin ficha no entra en la
biblioteca final porque después no puede auditarse ni reemplazarse
limpiamente.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.36 — Validación visual

**Procedimiento específico:** Evaluar silueta, valor, color, material,
escala, repetición, historia y gameplay. Comparar contra referencias de
la misma familia, no contra una imagen aislada. Registrar el defecto
exacto y corregir la regla que lo causó, no sólo el asset individual.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.37 — Validación procedural

**Procedimiento específico:** Crear pruebas automáticas y manuales para
solapes, compatibilidad de módulos, escalas, colisiones y anchors.
Probar al menos 50 ensamblajes antes de considerar estable una
gramática. Los errores deben producir diagnóstico legible: módulo
incompatible, ancho insuficiente, anchor inaccesible, etc.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.38 — Performance

**Procedimiento específico:** Medir antes de optimizar. Compartir meshes
y materiales, reducir nodos decorativos, instanciar repetición y limitar
físicas. Los Targetables y luces dinámicas deben reservarse para
elementos con función. Validar en el hardware objetivo y no asumir que
una optimización teórica elimina el stutter real.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.39 — LOD artístico

**Procedimiento específico:** Crear LOD por lectura, no sólo por
polígonos. El LOD lejano debe conservar silueta y color dominante.
Eliminar primero microgeometría, después detalles secundarios y sólo al
final alterar masas. Probar transiciones durante movimiento rápido para
evitar cambios visuales bruscos.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.

## 56.40 — Distribución urbana

**Procedimiento específico:** Trabajar de región a distrito, barrio,
manzana, edificio, fachada, módulo y prop. Cada nivel hereda
restricciones del anterior. Nunca generar edificios sin contexto urbano.
El generador debe recibir el contexto del distrito antes de elegir una
familia arquitectónica.

**Checklist de entrega:** - \[ \] Referencias separadas por función. -
\[ \] Módulo maestro aprobado. - \[ \] Variantes controladas. - \[ \]
Compatibilidades documentadas. - \[ \] Colisión revisada cuando
corresponda. - \[ \] Integración probada en una manzana. - \[ \] Lectura
a distancia comprobada. - \[ \] Repetición revisada. - \[ \] Presupuesto
técnico medido. - \[ \] Estado registrado como
CONCEPT/BLOCKOUT/APPROVED/MODEL/TEXTURE/ENGINE/VALIDATED/FROZEN.
