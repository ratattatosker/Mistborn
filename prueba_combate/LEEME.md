# Prueba de combate

Un patio, tú y uno, dos, tres o cinco soldados. Los tiempos salen de medir God of War Ragnarök contra sus enemigos básicos (`docs/INVESTIGACION/00_DECISIONES.md`, 2026-12-31 (13)). Escrita de cero, sin nada del combate del juego: del juego solo coge cuerpos, animaciones, capa, dagas, efectos, sonidos y piedra. El juego no la carga (`.gdignore`).

- Montarla: `prueba_combate/hacer.sh <carpeta vacía> [zip]`. Importar con Godot 4.8 y F5.
- `fighter.gd`: cuerpo común (moverse, frenada del impacto, empujón). `body_pose.gd`: piernas hacia un lado y pecho hacia otro, sacudida de la columna, carga del cuerpo (`wind`), brazos en guardia.
- `you.gd`: el jugador. Lo que vale cada golpe, en `WORTH`; esquiva, en `STEP`; margen de la parada, en `PARRY` (lo mismo que dura el anillo en blanco); prisa de cada golpe, en `QUICK`.
- `foe.gd`: el soldado. Sus ataques, avisos y alcance, en `ATTACKS`; golpes que aguanta antes de responder, en `BEARS`.
- `game.gd`: rondas, quién puede atacar (`room_for_one`), a quién le toca (`_called`: se acerca y entonces carga), cada cuánto (`BREATH`), dónde espera cada uno (`_places`), efectos y patio.
- `cam.gd`: cámara. `hud.gd`: vida, avisos, flechas, pausa. `stand_in*.gd`: lo mínimo que la capa y las dagas del juego piden para funcionar fuera de él.
- `robot.gd`: pelea solo y dice segundos y golpes por soldado y vida perdida: `godot --headless --fixed-fps 120 --path <carpeta> -s robot.gd -- <ronda 0..3> <blades|fists> <good|mash> [peleas]`.
- `avisos.gd`: comprueba cada ataque: el anillo se ve al menos medio segundo antes, la guardia en blanco para y la de antes solo frena: `godot --headless --fixed-fps 120 --path <carpeta> -s avisos.gd`.
