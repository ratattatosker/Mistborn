# Escenas horneadas de edificios

Esta carpeta recibe nueve escenas `.tscn` mediante `res://tools/bake_luthadel_buildings.gd` (ejecutar el EditorScript en Godot 4.7.2).

No contiene escenas de salida en el paquete fuente inicial porque el motor Godot no está disponible en el entorno que preparó PR177. Hasta hornearlas, `luthadel_street_preview.gd` genera los mismos edificios en tiempo de ejecución usando `luthadel_street_layout.gd` y `luthadel_building_generator.gd`.
