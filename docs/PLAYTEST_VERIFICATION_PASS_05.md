# Playtest Verification — Pass 05

Este protocolo es para una sesión gráfica con teclado y ratón. Los resultados automáticos no sustituyen estas pruebas.

## Preparación

1. Abrir el proyecto con Godot 4.7.2.
2. Ejecutar `scenes/traversal_test.tscn` con F5.
3. Activar F3 para ver estado de cámara, velocidad, objetivo, Focus y escala del mundo.
4. En F3, confirmar al inicio: Focus inactivo, mundo `1.00×`, Player/cámara `1.00×`.
5. Mantener la misma ruta y configuración al comparar intentos.

## A. Allomantic Focus básico

- Mantener `F`: el indicador debe pasar de 1.00× hacia 0.20×.
- Soltar `F`: debe volver a 1.00×.
- Repetir pulsaciones cortas, largas y varias activaciones consecutivas.
- Confirmar que el movimiento del Player, la cámara, giro de vista, UI y controles siguen a tiempo normal.
- Comprobar que Q/E no se bloquean ni reciben cooldown por activar/desactivar Focus.
- Observar si la transición de 0.08 s se percibe demasiado lenta, demasiado abrupta o correcta.

## B. Monedas y objetos dinámicos

- Crear Coin Jump (Space×2) en tiempo normal.
- Repetir manteniendo F antes de crear la moneda.
- Comparar velocidad de caída, contacto, rebote, recorrido y vida del proyectil.
- Mantener F y aplicar Steel a una moneda libre: observar si la respuesta del objeto queda demasiado débil o apropiada.
- Soltar F en mitad del vuelo: comprobar que la moneda retoma su velocidad sin salto visual desagradable.
- Verificar que moneda y líneas Sight no desaparecen ni parpadean.

## C. Iron y Steel con Focus

- En reposo, adquirir un anclaje con E y mantenerlo; activar Focus. El objetivo no debe cambiar.
- Repetir Q→E, E→Q y Q→F→E. Las interacciones pueden encadenarse sin cooldown.
- Mantener Q/E durante Focus: el poder debe continuar sobre el objetivo ya adquirido.
- Cambiar la cámara durante Focus: no debe causar retargeting.
- Hacer pruebas a 15, 25 y cerca de 34 m/s. Registrar si Focus mejora la decisión o la capacidad de corrección.

## D. Pregunta central de diseño: ¿Focus ayuda con anclajes estáticos?

Los edificios y farolas no se ralentizan porque ya están inmóviles. El Player y la cámara continúan a velocidad normal. Por tanto Focus no aumenta automáticamente el tiempo espacial para apuntar a una farola.

- Comparar una misma maniobra sin Focus y con Focus.
- Observar si la concentración/lectura temporal ayuda aunque el anclaje sea estático.
- Si no ayuda, no aumentar artificialmente la potencia ni cambiar las leyes de Iron para justificar Focus. Evaluar su función principal sobre monedas, proyectiles, enemigos y props móviles.

## E. Cámara

- Activar Focus estando quieto: no debe producir un FOV extra.
- Activar Focus a 15, 25 y 34 m/s: comprobar FOV y look-ahead.
- Comprobar que la cámara y ratón continúan a 1× y que Focus no añade tirones.
- Comparar mirar al objetivo durante Iron a velocidad alta y con Focus.

## F. Traversal sostenido

Realizar al menos tres intentos de cada escala orientativa:
- Corto: 8–12 s.
- Medio: 15–25 s.
- Largo: 30–45 s.

Registrar con F6. Estas bandas sirven para segmentar los ensayos, no son metas impuestas ni duraciones óptimas validadas.

Para cada intento, anotar después:
- Diversión percibida (1–7).
- Deseo de repetir (1–7).
- Sensación de control (1–7).
- Frustración (1–7).
- Si Focus fue útil, indiferente o perjudicial.
- Cuándo se perdió la línea o el objetivo.

## G. Límite de esta build

El distrito no contiene enemigos ni NPC móviles. Focus ralentiza la moneda y cualquier objeto que se registre con el manager, pero la integración temporal de futuros CharacterBody/IA/AnimationPlayer/proyectiles de combate todavía debe programarse. No marcar la cobertura de combate como verificada.

## H. Rendimiento

Probar en el hardware real. Registrar FPS y frame time normal y con Focus, especialmente si hay muchas monedas. Headless/llvmpipe no es una referencia de rendimiento de la máquina del usuario.

## Resultado que debe volver al desarrollo

Enviar el CSV `user://traversal_trials_v3.csv` y las notas de A–H. Lo más importante es distinguir: problema de fuerza, problema de adquisición, problema de cámara, falta de utilidad de Focus, o simple falta de legibilidad del objetivo.
