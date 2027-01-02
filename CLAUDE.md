# Mistborn — guía del agente

Juego de sigilo en Godot 4.8 (GDScript), renderer Forward+, equipo objetivo i3-7100U + Intel HD 620. El usuario es el director: responde siempre en español.

## Presupuesto de tokens (máxima prioridad)

Cada token cuenta; la potencia se conserva con lecturas precisas, no con lecturas amplias.

- **Antes de escribir algo nuevo, mira `docs/MAPA_SISTEMAS.md`** (dónde vive cada sistema). Si añades un sistema, añádelo al mapa.
- **Lee quirúrgico.** `grep -n` para ubicar y `sed -n A,Bp` para el rango; nunca un fichero grande entero. Los más grandes: `scripts/ai/guard.gd` (~4000 líneas), `allomancy/targeting_controller.gd`, `player/player_controller.gd`, `player/external_character.gd`, `metals/steel_controller.gd`, `player/melee_controller.gd`, y la ciudad (`city/luthadel_district.gd`, `city_landmarks.gd`, `city_pieces.gd`, ~1000 cada uno).
- **Edita en lote.** Varias sustituciones en uno o más ficheros: un solo `python3` con `assert s.count(a)==1` por sustitución. Un cambio de una línea: `sed -i`.
- **Sin relecturas.** Lo editado no se vuelve a leer para comprobarlo; lo prueba el test.
- **Tests mínimos al iterar.** Al iterar, corre solo la suite tocada. La regresión completa, una vez por tanda y en segundo plano.
- **Salida filtrada.** Toda orden de Godot pasa por `grep -E` o `tail` con el patrón que importa (`SCRIPT ERROR`, `FAIL`, la etiqueta de la sonda).
- **Preguntas agrupadas.** Las dudas del director, juntas en un `AskUserQuestion` de hasta 4 preguntas, antes de programar. Lo decidido en las rondas del 2027-01-01 (sección (6) de `00_DECISIONES.md`) se integra sin volver a preguntar; se pregunta lo que no esté decidido o no encaje.
- **Respuestas finales cortas:** qué cambió, riesgo, lo no hecho. Sin recapitular el proceso.
- **Subagentes solo si el director los pide.**

## Godot sin pantalla

- Motor: **4.8** (director, 2026-12-23). Si `godot --version` dice otra cosa, instala el binario oficial de GitHub y comprueba su SHA-512 (está en `.github/workflows/regression.yml`).
- Importar tras crear un script con `class_name`: `timeout 900 godot --headless --path . --import` (si sale «Could not parse global class», repetir).
- Una suite: `tools/t.sh <suite>` (la busca en `tests/` o `scenes/`, pone el tiempo de espera y deja solo fallos y resultado; el log va a `$LOG`).
- Regresión (24 suites): `R=<scratchpad>/reglogNN; mkdir -p $R; JOBS=3 LOG_DIR=$R timeout 1700 tools/run_regression.sh > $R/out.txt 2>&1`; última línea `REGRESSION failed=0 of 24`. `JOBS=3` las corre de tres en tres; las que cronometran van solas al final.
- Capturas y fps: `xvfb-run -a -s "-screen 0 1280x720x24" godot --path . -s sonda.gd` (Forward+ necesita `apt-get install -y mesa-vulkan-drivers`; Compatibility: añade `--rendering-driver opengl3`). Las cifras son de render por software: sirven para comparar, no para la HD 620.
- Partida a ciegas con capturas: `tools/arnes/` (`LEEME.md`); guiones y capturas al scratchpad. Hojas de capturas con `tools/arnes/hoja.py` (máx. 1280 px).
- **Sondas** (`extends SceneTree`, tipos explícitos: los warnings son errores) viven en el scratchpad, nunca en el repo.
- Shaders que leen profundidad ya tienen ramas `#if CURRENT_RENDERER == RENDERER_COMPATIBILITY`; mantenlas al tocarlos.

## Ritual de entrega (tras cada edición del repo)

1. Commit y push a la rama de trabajo. Mensaje sin identificadores de modelo, con las líneas de atribución que indique el sistema.
2. Regresión completa. Solo con `failed=0`: `git fetch -q origin main && git merge-base --is-ancestor origin/main HEAD && git push -q origin HEAD:main` (si `main` divergió, pregunta).
3. Zips en la raíz y envío por chat (solo los de la última edición de la tanda):
   ```
   rm -f Mistborn_*.zip; S=$(git rev-parse --short HEAD)
   git archive --format=zip -o Mistborn_DOCUMENTADO_$S.zip HEAD
   git archive --format=zip -o Mistborn_JUEGO_$S.zip HEAD -- project.godot $(git ls-files assets scenes scripts | grep -v '\.md$' | grep -v 'scenes/player_core_playtest.tscn')
   ```
   DOCUMENTADO = repo entero; JUEGO = solo lo necesario para jugar.

PR solo si se pide.

## Diseño (manda sobre la biblia)

- Decisiones del director: `docs/INVESTIGACION/00_DECISIONES.md`, la fuente de verdad; cada decisión nueva se añade ahí. La biblia (`docs/BIBLIA/`) se actualiza cuando cambia una regla de juego.
- Prioridad: sigilo > combate > moverse.
- **La prueba de la décima vez** (director, 2027-01-02: «será un juego, no una serie de cosas que solo pasan una vez»): toda pieza que se repite dice qué hace distinta la décima. Las marcadas **AÚN NO** en `docs/LO_QUE_HAY_Y_LO_QUE_FALTA.md` se preguntan antes de programarlas.
- Sin avivar ningún metal. Sin arrastre de Peltre.
- Canon de los libros (trilogía Era 1, leída entera): `docs/LORE/` (empieza por `01_CANON_ESENCIAL.md`). Informa; manda `00_DECISIONES.md`.
- Investigación = solo investigación; se programa con petición explícita. Webs con 403 (coppermind, fandom, pcgamingwiki): marcar «sin verificar».

## Trampas conocidas

- Teclas F4–F8 ya tienen acciones de depuración (`scripts/input_setup.gd`); 5 = «esto no me gusta», M = mapa, J = libro de viajes; libres: 6–0. 1 y 2 = puños y dagas, 3 reservada a otro modo de combate; al apuntar con Latón y Cinc, 1–4 son sus empujones; con F3 abierto, 1–4 son diagnóstico.
- `assets/characters/character.glb` lo reimporta el director: se usa tal cual, sin tocar sus materiales. Si falta, el juego avisa en pantalla.
- Inicio de partida: `START`/`START_YAW` en `luthadel_district.gd`; al morir se reaparece en el refugio (`SPAWN`).
- La ciudad sale de un plano generado (`assets/city/luthadel.json`): no se edita a mano, se cambia en `tools/luthadel/` (`LEEME.md`).
- La partida se guarda en `user://`; en sondas y tests, `MistbornProgress.file = ""` antes de añadir la ciudad para no leerla ni pisarla.
- Medir antes de optimizar: la ciudad son cajas (de 80 000 a 315 000 triángulos a la vista); el coste está en efectos de pantalla (bruma volumétrica, glow), no en geometría.
