# Índice de documentación vigente — Pass 25

## Empezar aquí
- `00_LEEME_PRIMERO.md` — qué hay en esta build y cómo probarla.
- `PROJECT_STATE.md` — estado real de cada sistema y validación ejecutada.
- `MISTBORN_HANDOFF_PROMPT.md` — resumen para continuar el trabajo.
- `CHANGELOG.md` — historial por pase.

## Contrato maestro
Tres documentos forman el contrato maestro. Si dos documentos chocan, manda el primero de esta lista que trate el tema:
1. `docs/BIBLIA/00_INDICE.md` — diseño: qué debe ser el juego.
2. `PROJECT_STATE.md` — qué está implementado y qué validación se ejecutó.
3. Este índice — qué documento manda en cada tema.

## Biblia de diseño (manda sobre todo lo demás)
- `docs/BIBLIA/00_INDICE.md` — pilares P01–P12, referencias R01–R30, especificaciones de Acero/Hierro, cámara, Peltre/Estaño, Zinc/Latón, HUD y checklist Q-xx. Incluye el análisis del vídeo de juego del 2026-12-07.

## Contratos vigentes
- `docs/PASS_25_FEEDBACK_BETA.md` — **manda sobre todo lo anterior en física y caídas**: gravedad 15, salto 2 m, vuelo ×0,60, fuerza ×1,86, 4 de daño por m/s, agarre a pared, Estaño quemado = bruma despejada y contornos a la vista, moneda rápida contra el empuje. Respuesta punto por punto al beta tester. 15 suites, 299 casos, 0 fallos.
- `docs/PASS_25_CONTROLES_NPC_TEJADOS.md` — **manda sobre Pass 23/24 en controles**: C agacharse, capa solo visual, moneda solo con Espacio×2, aterrizaje con moneda, NPC con filtro de color, tejados a saltitos y colisiones de tejados corregidas. 16 suites sin fallos.
- `docs/PASS_24_BIBLIA_PELTRE_ESTANO.md` — (Pass 25 cambió agacharse a C y sustituyó el aterrizaje con Z por el aterrizaje con moneda) aterrizaje con Z a tiempo (S-PE-03), salto cargado (S-PE-01), fatiga y arrastre (S-PE-02), aturdimiento del Estaño por luz y ruido (S-ES-03/04). Ejecutado en Godot 4.7.2: 7/7; regresión de 15 suites sin fallos.
- `docs/PASS_23_BIBLIA_ACERO_HIERRO.md` — **manda sobre Pass 22 en controles de Acero**. Cubre: intent sin inclinación de cámara (S-AC-01), Empujar abajo con Espacio mantenido y sin doble toque (S-AC-04), indicador TÚ/METAL, línea fina, cámara, tacto e interruptor `bible_controls`. Ejecutado en Godot 4.7.2 (parte 4 del documento): 12 suites sin fallos. Pass 25 revierte el «sin doble toque»: la moneda vuelve a ser Espacio×2.
- `docs/TUTORIAL.md` — tutorial: referencias y cómo se aplican, lecciones, medallas, medidas que condicionan la geometría, cómo ajustarlo y probarlo.
- `docs/PASS_22_MOVIMIENTO_RENDIMIENTO.md` — calidad por preset, VSync, resolución dinámica, rearme de Q/E y alcance 35→42 m, caídas (moneda de frenado, Reflejo de Peltre, límite, aviso), cornisas con poderes, apuntado único con «Q · ESTE» y ratón, CPU, limpieza, F9; ajustes y prueba manual.
- `docs/PASS_21_GUARDIAS_SIGILO.md` — guardias, detección, indicadores, monedas como distracción; pruebas y protocolo manual.
- `docs/PASS_20_RUEDA_PELTRE_ESTANO_BRUMA_ESCUCHA.md` — rueda, tiempo, controles, Peltre, frascos, Estaño, escucha, noche de bruma; auditoría, pruebas, protocolo manual.
- `docs/PASS_19_PELTRE.md` — base del Peltre (superado en controles y frascos por Pass 20).
- `docs/PASS_18_CIUDAD_RENDIMIENTO.md` — ciudad, calidad, opciones, benchmark.
- `docs/PASS_17_APUNTADO_HIBRIDO.md`, `docs/PASS_16_FLOTACION_LINEAS_IMAN.md`, `docs/PASS_15_CAMARA_PODERES_ARTE.md` — Acero/Hierro, apuntado, flotación, cámara.
- `docs/CURRENT_ALLOMANCY_SPEC.md` — contratos base de Acero/Hierro/targeting (de Pass 13). Su cabecera Pass 25, la primera, manda sobre las cabeceras y secciones antiguas.
- `docs/ALLOMANCY_MASS_RESPONSE_CURRENT.md` — respuesta binaria por masa y cadena de bloqueo (coincide con `scripts/allomancy/allomantic_force_model.gd`).

## Temas técnicos vigentes
- `docs/UAL1_STANDARD_ANIMATION_INTEGRATION.md` y `docs/CHARACTER_EXTERNAL_ASSET.md` — modelo GLB del personaje y animaciones UAL1.
- `docs/RENDERER_HOTKEY_SWITCH.md` — F8: reinicio en el otro renderer.
- `docs/LIBRARIES_FROZEN_UNTIL_DIRECTOR_REOPENS.md` — librerías de Luthadel congeladas: no se tocan sin orden del director. Por esta política no se ha tocado `docs/luthadel_art_direction/` (40 plantillas vacías).

## Investigación externa
- Paquete `Mistborn_P04_Entrega_v1.26` (fuera del proyecto): P-06 percepción, P-07 Peltre, P-09 rueda. Analiza otro árbol de código (PR137/PR138): se usan sus contratos, no sus rutas.

## Pruebas
- `tools/run_regression.sh` — lista única de suites de regresión; cualquier suite nueva se añade ahí.
- `docs/REFACTOR_LIMPIEZA_2026-12-08.md` — limpieza interna sin cambios de comportamiento: registro de borrados, movimientos y lo que queda pendiente de autorización.
- `docs/AUDITORIA_2026-12-08.md` — auditoría completa del juego (diseño, fidelidad a Mistborn, controles, arte, audio, técnica, proceso) con propuestas por niveles. Capturas: `docs/capturas/auditoria_2026-12-08.jpg`.
- `docs/AUDITORIA_NUMEROS_2026-12-08.md` — números medidos de Acero, Hierro, Peltre y Estaño, comparados con referencias verificables.
- `docs/MOVIMIENTO_DINAMICO_2026-12-08.md` — **manda en Acero, Hierro, salto con moneda, rebote, gravedad del vuelo y Estaño** (por encima de la biblia, a petición del director): golpes al empezar cada acción, arcos en las cadenas, referencias, medidas antes/después y cómo volver atrás.
- `docs/MENOS_FLOTACION_MONEDA_DISPARO_2026-12-08.md` — manda en salto normal, aterrizaje y moneda como disparo; en gravedad del vuelo y salto con moneda la sustituye `docs/MOVIMIENTO_DINAMICO_2026-12-08.md`.
- `docs/INVESTIGACION_GRAVEDAD_2026-12-08.md` — investigación de gravedad. Ya no manda en el tope de 15 m/s de Espacio (borrado) ni en el Estaño: ver `docs/MOVIMIENTO_DINAMICO_2026-12-08.md`.
- `docs/INVESTIGACION_MOVIMIENTO_FEEL_2026-12-08.md` — investigación (sin cambios de código): el salto de un solo Space medido en Luthadel (1,80 m, la cámara lo tapa al seguirlo 1:1) y propuesta para rehacer el núcleo de Acero/Hierro por velocidad objetivo en vez de fuerzas. Probe: `tests/single_jump_camera_probe.gd`.

## Histórico (no vigente)
- **Regla:** todo documento vigente aparece arriba. El resto está en `docs/historico/`, aunque su título o su texto digan «CURRENT», «actual», «vigente» o «fuente de verdad». Los más engañosos llevan además en su primera línea un aviso «Vigencia (2026-12-08): HISTÓRICO».
- `docs/historico/` — documentos de Pass 05–14, contratos sueltos de Steel/Iron/Coin/cámara anteriores a Pass 15, informes de validación de Pass 05–13, rendimiento de Pass 08, baseline de la librería de casas V0.3, README de Pass 13 y las secciones del LEEME de Pass 04 a Pass 21. Conservados como registro.
