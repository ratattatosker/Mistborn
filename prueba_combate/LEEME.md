# Prueba de combate

Un patio, tú y uno, dos, tres o cinco soldados. Los tiempos salen de medir God of War Ragnarök contra sus enemigos básicos (`docs/INVESTIGACION/00_DECISIONES.md`, 2026-12-31 (13) y (14)). Escrita de cero, sin nada del combate del juego: del juego solo coge cuerpos, animaciones, capa, dagas, efectos, sonidos y piedra. El juego no la carga (`.gdignore`).

- Montarla: `prueba_combate/hacer.sh <carpeta vacía> [zip]`. Importar con Godot 4.8 y F5.
- `fighter.gd`: cuerpo común (moverse, frenada del impacto, empujón). `body_pose.gd`: piernas hacia un lado y pecho hacia otro, sacudida de la columna, carga del cuerpo (`wind`), brazos en guardia.
- `you.gd`: el jugador. Lo que vale cada golpe, en `WORTH`; esquiva, en `STEP`; margen de la parada, en `PARRY` (lo mismo que arde el anillo cerrado), lo que perdona después del golpe, en `LATE`, y el castigo por machacar la tecla, en `AGAIN`; marcar, en `mark`; la guardia se gira sola hacia quien va a pegarte (`_face_the_blow`); prisa de cada golpe, en `QUICK`.
- `foe.gd`: el soldado. Sus ataques, avisos y alcance, en `ATTACKS`; golpes que aguanta antes de responder, en `BEARS`.
- `game.gd`: rondas, quién puede atacar (`room_for_one`), a quién le toca (`_called`: se acerca y entonces carga), cada cuánto (`BREATH`), dónde espera cada uno (`_places`), efectos y patio. Nadie empieza un golpe si no lo ves (`seen`), salvo que lleves 2,6 s dándole la espalda.
- `ink_cut.gd`, `ink_cut.gdshader`: el impact frame del último enemigo, tres dibujos (`DRAWN`) de un doceavo de segundo.
- `cam.gd`: cámara. `hud.gd`: vida, avisos, flechas, pausa. `stand_in*.gd`: lo mínimo que la capa y las dagas del juego piden para funcionar fuera de él.
- `robot.gd`: pelea solo y dice segundos y golpes por soldado y vida perdida: `godot --headless --fixed-fps 120 --path <carpeta> -s robot.gd -- <ronda 0..3> <blades|fists> <good|mash> [peleas]`.
- `avisos.gd`: comprueba cada ataque: el anillo se ve al menos medio segundo antes, la guardia con el anillo cerrado para y la de antes solo frena, de frente y por la espalda: `godot --headless --fixed-fps 120 --path <carpeta> -s avisos.gd`.
