# Mistborn — Luthadel Traversal Test District 004

## Pass 13 — Allomantic Focus Maneuver Assist

**Motor:** Godot 4.7.2 · **Renderer solicitado:** Forward+ (fallback Compatibility) · **Escena inicial:** `scenes/traversal_test.tscn`.

**Controles:** `WASD` movimiento · `Shift` sprint · `Space` salto/Coin Jump · `Q` Steel · `E` Iron · `Ctrl` mantener Focus · `V` Sight toggle · `F3` depuración · `F5` reset · `F6` grabación · `F7` escala 3D · `F8` renderer switch.

Focus ya no es una pausa completa. Mientras mantienes Ctrl, los actores dinámicos registrados se ralentizan hacia `0.20×`, pero el jugador sigue moviéndose, cayendo, saltando y apuntando a velocidad normal. La caída se amortigua a `0.45×` gravedad, la dirección aérea responde a `1.80×` y existe una ventana de continuidad de `0.55 s` después de soltar Ctrl. No añade impulso vertical ni convierte al personaje en un globo.

Puedes mantener Q/E para preparar un anclaje durante Focus. Si ya había una acción Steel/Iron en curso, se suspende y libera el objetivo viejo sin borrar tu inercia. Al soltar Ctrl, la tecla mantenida actúa sobre el nuevo anclaje válido en el primer tick. Se corrigió también un bloqueo en el que mantener `E` para apuntar impedía el movimiento WASD. El anclaje preparado ahora permanece seleccionado si el retículo se desplaza ligeramente pero el objetivo sigue siendo físicamente válido. Además, el cierre de una acción Iron ya no puede borrar el objetivo activo de Steel, ni viceversa.

Iron conserva la atracción radial continua y el target lock por pulsación fuera de Focus. Steel/Iron activos mantienen su ayuda de caída más fuerte (`0.24×` gravedad, límite `7.5 m/s`). Focus usa `MistbornWorldTimeController`; las monedas ralentizan de forma continua y no se congelan. En este distrito las monedas son los actores móviles integrados; la ciudad y los anclajes son estáticos.

**Validación automatizada:** Player Core **47/47** · Traversal Feel **22/22** · distrito estático **15/15** · Luthadel estático **16/16** · Luthadel runtime smoke PASS · Godot editor scan PASS. El tacto del movimiento, la continuidad de cadenas y el rendimiento en la GPU del usuario requieren playtest local.

Documentos activos: `docs/historico/ALLOMANTIC_FOCUS_MANEUVER_ASSIST_PASS_13.md`, `docs/historico/PLAYTEST_VERIFICATION_PASS_13.md`, `docs/CURRENT_ALLOMANCY_SPEC.md` y `MISTBORN_PASS_13_VALIDATION_REPORT.md`. Pass 12 se conserva como historial, no como contrato actual.

## Performance y movimiento — Pass 06 (histórico; sustituido por la configuración Pass 10)

- Corregido W hacia atrás: el movimiento usa la base global de la cámara y respeta el yaw heredado del jugador.
- El distrito de traversal ya no construye una segunda ciudad dentro de su escena.
- Perfil Performance activo: fachadas en lotes espaciales de 140 m, tres paletas de materiales por lote, descarte de visuales estáticos a 285 m, sombras desactivadas y escala 3D 0,40×. El minimapa de la ciudad de producción se omite en este distrito; `main.tscn` conserva el minimapa por defecto.
- Sight reutiliza su caché de candidatos y evita repetir pruebas de oclusión/previsualización en cada frame.
- Probe llvmpipe tras calentamiento: 4.005 nodos, 119 draw calls, 821 objetos renderizados, 24,95 MB de memoria de vídeo y 28 FPS promedio; Sight activo también promedió 28 FPS. Esos FPS no predicen el rendimiento de la GPU del usuario.
- Ver `docs/historico/PERFORMANCE_OPTIMIZATION_PASS_06.md` y `docs/historico/PLAYTEST_VERIFICATION_PASS_06.md`.


## Traversal Feel Pass 07 — WASD, UAL2 bridge and quality (histórico)

- Grounded movement is camera-relative strafe: W/S move along camera heading; A/D strafe without rotating the avatar into each lateral vector. In air, the visual may face actual travel direction.
- `Visual` supports an external humanoid `AnimationLibrary` resource (default library name `UAL2_Standard`) with retargeted tracks rooted at the character instance. The actual user GLB/UAL2 files are not included in this development archive; final clip/axis validation remains pending.
- `Model Forward Offset Degrees` is editable in the Inspector, including at runtime.
- Allomantic Sight permits up to eight lines, with thicker brighter ribbons for the reduced-resolution compatibility renderer. Roof anchor density was increased in Pass 07 relative to Pass 06.
- Default 3D render scale is 0.50 for integrated GPUs; F7 cycles 0.55, 0.60, 0.45 and 0.50. At 1280x720 these scales render 640x360, 704x396, 768x432 and 576x324 respectively. Interface remains native resolution. The Compatibility renderer uses bilinear scaling; FSR is not available in that renderer.
- Focus is activated by holding Ctrl; V toggles Sight.

## Configuración Pass 10 — histórico, supersedido por Pass 12

- Renderer solicitado: Forward+; ruta Vulkan real pendiente de validar en la HD 620 del equipo objetivo.
- FSR1 0.82 como escala inicial; F7 cambia 0.70 / 0.78 / 0.86 / 0.94. En Compatibility, escala 3D nativa (1.0) para evitar blur.
- Focus Pass 10 (histórico): ralentización 0.20×, gravedad 0.55× y air steering 1.65×. Sustituido temporalmente por la hard pause de Pass 12; Pass 13 restaura la cámara lenta selectiva y amplía la asistencia de maniobra.
- Sight: V toggle, hasta 12 líneas. Q/E adquieren un objetivo según reacción física real y vector completo WASD+Space; el objetivo queda fijo hasta soltar.
- Anclajes: once placas metálicas físicas alrededor del spawn y rigging elevado. No generan impulsos por sí solos.
- Validación: Player Core 43/43; Traversal Feel 22/22; distrito 15/15; Luthadel 16/16. Forward+ hardware y UAL2 importado requieren validación en el PC del usuario.


## Renderer toggle — Pass 11

- `F8` alternates between Forward+ and Compatibility. Renderer changes require a restart because Godot initializes the rendering method before the scene runs.
- The key launches a second instance of the same Godot executable with `--rendering-method`, then closes the previous game instance after successful process creation.
- Editor-launched projects are started with an explicit `--path` to the current project; exported desktop builds relaunch without editor-only project path arguments.
- Last requested renderer is saved in `user://renderer_preference.cfg`.
- F3's performance panel displays the actual active renderer and rendering driver, including automatic fallback.
- This is not a live renderer mutation. Switching resets the current run to the main scene.
- Renderer toggle helper tests: `godot --headless --path . --script res://tests/renderer_switch_playtest.gd`.


Current Focus contract: `docs/historico/ALLOMANTIC_FOCUS_MANEUVER_ASSIST_PASS_13.md`. Manual verification: `docs/historico/PLAYTEST_VERIFICATION_PASS_13.md`.
