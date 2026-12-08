# Informe de validación — Mistborn 004 Pass 13 (vigente)

La autoridad de validación actual es `MISTBORN_PASS_13_VALIDATION_REPORT.md`.

| Comprobación | Resultado |
|---|---:|
| Godot 4.7.2 editor import/parse | PASS |
| Player Core runtime | **47/47 PASS** |
| Traversal Feel runtime | **22/22 PASS** |
| Distrito estático | **15/15 PASS** |
| Luthadel estático | **16/16 PASS** |
| Luthadel runtime smoke | PASS |

Pass 13 retira la pausa completa de Pass 12. Focus ralentiza el mundo dinámico registrado a 0.20×, mantiene al jugador móvil y añade asistencia aérea y continuidad de poderes. El detalle de cobertura y límites está en el informe de Pass 13. Los pases históricos que siguen a continuación no definen el comportamiento vigente.

---

# Informe de validación — Mistborn 004 Pass 10 (histórico; vigente Pass 13)

## Estado histórico Pass 10

Este informe conserva los resultados de Pass 10. La validación activa está en `MISTBORN_PASS_13_VALIDATION_REPORT.md`, con Player Core 47/47 y el contrato Focus Maneuver Assist.

## Resultados reproducibles

| Comprobación | Resultado |
|---|---:|
| Godot 4.7.2 editor import/parse | PASS |
| Player Core runtime | 43/43 PASS |
| Traversal Feel runtime | 22/22 PASS |
| Distrito estático | 15/15 PASS |
| Luthadel estático | 16/16 PASS |
| Targeting W / Space / W+Space con Steel e Iron | 6/6 combinaciones con candidatos físicos compatibles |
| Forward+ en Xvfb | No verificable: falta `VK_KHR_surface`; se activa fallback Compatibility |

## Cambios Pass 10

- Selector direccional 3D: W/S/A/D y Space se combinan; se rankean candidatos por la reacción física real sobre el jugador. Sin fuerza sintética, sin retargeting durante una pulsación y sin adquisición si no existe un candidato suficientemente alineado.
- Spawn: once placas metálicas físicas y rigging elevado para permitir respuestas ascendentes y diagonales reales.
- Focus: Ctrl mantenido; mundo dinámico registrado a 0.20×, Player/cámara/input/UI a 1×; gravedad descendente 0.55× y steering aéreo 1.65× cuando no actúa Steel/Iron. No crea impulso vertical.
- Steel/Iron: gravedad de descenso 0.24× y límite de caída 7.5 m/s durante acción o ventana de encadenamiento.
- Forward+: FSR1 0.82, MSAA y efectos caros desactivados; fallback Compatibility vuelve a resolución 3D nativa para evitar blur.

## Limitaciones y verificación manual

1. El entorno Xvfb no expone Vulkan surface extensions; no se ha medido Forward+ sobre la Intel HD 620 del usuario.
2. El distrito no contiene enemigos/NPC/proyectiles móviles; Focus ralentiza los objetos dinámicos registrados, principalmente monedas.
3. La diversión y control del traversal, la comodidad de Focus, el ápice del salto y la legibilidad de anclajes necesitan playtest humano.
4. UAL2 Standard no está incluido en el archivo de proyecto; la importación local del modelo/esqueleto/animaciones no se ha validado desde este entorno.
5. Las ejecuciones headless pueden dejar advertencias RID/RendererDummy al cerrar; las suites alcanzan sus marcadores PASS.

## Guía histórica Pass 10

Ejecutar `docs/historico/PLAYTEST_VERIFICATION_PASS_10.md` y revisar `docs/historico/PERFORMANCE_FORWARD_PLUS_PASS_10.md`. Para el Focus activo usar `docs/historico/PLAYTEST_VERIFICATION_PASS_12.md` y `docs/historico/ALLOMANTIC_FOCUS_HARD_PAUSE_PASS_12.md`.


# Pass 11 — F8 renderer hotkey

| Check | Result |
|---|---:|
| Godot 4.7.2 editor import/parse | PASS |
| Player Core runtime | 43/43 PASS |
| Traversal Feel runtime | 22/22 PASS |
| District static | 15/15 PASS |
| Luthadel static | 16/16 PASS |
| Renderer helper/input tests | 12/12 PASS |
| Actual child-process switch probe | PASS (new process started with `gl_compatibility`, exited code 0) |
| Launch from path containing spaces | PASS |
| Command-line Forward+ startup probe | PASS |
| Command-line Compatibility startup probe | PASS |

F8 uses `OS.create_instance()` to start the same Godot executable with the alternate `--rendering-method`, then exits the previous game instance after successful process creation. Renderer changes are restart-based, not in-place. When the game is launched from the editor, the new instance receives an explicit `--path`; an exported desktop binary does not. The chosen renderer is stored in `user://renderer_preference.cfg`. F3 reports the actual active renderer and driver, so automatic fallback remains visible.

The active renderer was verified in headless startup probes, and the child-process launch was verified with the actual Godot 4.7.2 executable. A physical keypress/UI test on the user's Windows machine remains a manual check. The headless dummy renderer continues to emit known RID/resource shutdown warnings; all listed tests exit successfully.


## Validación vigente — Pass 13

Ver `MISTBORN_PASS_13_VALIDATION_REPORT.md`: Player Core 47/47; Traversal Feel 22/22; distrito estático 15/15; Luthadel estático 16/16; Luthadel runtime smoke PASS; Godot editor scan PASS.
