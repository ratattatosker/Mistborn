# Mistborn 001/5 — Allomantic Sight: Chakra Threads + Aura

## Estado
IMPLEMENTADO.

## Cambio visual principal
Allomantic Sight ahora separa deliberadamente dos lenguajes visuales:

1. **Hilos de conexión:** una conexión gruesa por objetivo, larga y claramente visible, con núcleo caliente cian/blanco, glow suave, movimiento eléctrico, variación y pequeños cortes/zonas oscuras que rompen la perfección de una línea de neón. El origen usa una mano del personaje cuando el esqueleto la permite.
2. **Aura del metal:** 2–3 capas gruesas de inverted-hull alrededor de cada objeto metálico válido, usando todas sus mallas visuales, con expansión progresiva, turbulencia, pulsación y lenguas externas largas/irregulares. No se comporta como un simple outline de selección.

## Correcciones respecto al pase anterior
- Las líneas ya no son un único ribbon rectangular.
- Las líneas generan varios hilos paralelos y discretamente ondulados.
- Se añadió breakup eléctrico y pequeñas interrupciones de alpha para el aspecto de filamento vivo.
- Los contornos tienen más separación respecto a la silueta y desarrollan picos/crestas exteriores.
- El sistema de objetivos conserva la prioridad contextual y el límite de líneas de Allomantic Sight.
- El personaje expone `AllomanticSightOrigin` desde una mano; si no existe ese hueso, se usa `TargetPoint`.
- El cargador de personaje acepta `character.glb`, `character.fbx` o cualquier `.glb/.fbx` colocado dentro de `res://assets/characters/`.

## Validación pendiente
La comprobación visual final y la compilación de shaders requieren ejecutar el proyecto en Godot 4.7.x.


## Corrección posterior — V001.5-FIX2

- Líneas de Sight reducidas a una conexión gruesa por objetivo.
- Aura ampliada y aplicada a todas las mallas del objeto metálico, no sólo al proxy Targetable.
- Steel/Iron reciben línea visual más gruesa.
- Coin Jump fijado a la secuencia Shift+Space+Space.
- Adquisición Allomántica usa un radio de pantalla más permisivo sin eliminar LOS/rango.
- El personaje ignora AnimationTree importado y no puede confundir `crouch_idle` con `idle`.
- Modelo externo recibe offset de orientación de 180° por defecto para corregir el eje frontal observado.
