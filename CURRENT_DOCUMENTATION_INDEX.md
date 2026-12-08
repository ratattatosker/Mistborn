# Índice de documentación vigente — Pass 25

## Empezar aquí
- `00_LEEME_PRIMERO.md` — qué hay en esta build y cómo probarla.
- `PROJECT_STATE.md` — estado real de cada sistema y validación ejecutada.
- `MISTBORN_HANDOFF_PROMPT.md` — resumen para continuar el trabajo.
- `CHANGELOG.md` — historial por pase.

## Biblia de diseño (manda sobre todo lo demás)
- `docs/BIBLIA/00_INDICE.md` — pilares P01–P12, referencias R01–R30, especificaciones de Acero/Hierro, cámara, Peltre/Estaño, Zinc/Latón, HUD y checklist Q-xx. Incluye el análisis del vídeo de juego del 2026-12-07.

## Contratos vigentes
- `docs/PASS_25_FEEDBACK_BETA.md` — **manda sobre todo lo anterior en física y caídas**: gravedad 15, salto 2 m, vuelo ×0,60, fuerza ×1,86, 4 de daño por m/s, agarre a pared, Estaño quemado = bruma despejada y contornos a la vista, moneda rápida contra el empuje. Respuesta punto por punto al beta tester. 15 suites, 299 casos, 0 fallos.
- `docs/PASS_25_CONTROLES_NPC_TEJADOS.md` — **manda sobre Pass 23/24 en controles**: C agacharse, capa solo visual, moneda solo con Espacio×2, aterrizaje con moneda, NPC con filtro de color, tejados a saltitos y colisiones de tejados corregidas. 16 suites sin fallos.
- `docs/PASS_24_BIBLIA_PELTRE_ESTANO.md` — aterrizaje con Z a tiempo (S-PE-03), salto cargado (S-PE-01), fatiga y arrastre (S-PE-02), aturdimiento del Estaño por luz y ruido (S-ES-03/04). Ejecutado en Godot 4.7.2: 7/7; regresión de 15 suites sin fallos.
- `docs/PASS_23_BIBLIA_ACERO_HIERRO.md` — **manda sobre Pass 22 en controles de Acero**. Cubre: intent sin inclinación de cámara (S-AC-01), Empujar abajo con Espacio mantenido y sin doble toque (S-AC-04), indicador TÚ/METAL, línea fina, cámara, tacto e interruptor `bible_controls`. Ejecutado en Godot 4.7.2 (parte 4 del documento): 12 suites sin fallos.
- `docs/TUTORIAL.md` — tutorial: referencias y cómo se aplican, lecciones, medallas, medidas que condicionan la geometría, cómo ajustarlo y probarlo.
- `docs/PASS_22_MOVIMIENTO_RENDIMIENTO.md` — calidad por preset, VSync, resolución dinámica, rearme de Q/E y alcance 35→42 m, caídas (moneda de frenado, Reflejo de Peltre, límite, aviso), cornisas con poderes, apuntado único con «Q · ESTE» y ratón, CPU, limpieza, F9; ajustes y prueba manual.
- `docs/PASS_21_GUARDIAS_SIGILO.md` — guardias, detección, indicadores, monedas como distracción; pruebas y protocolo manual.
- `docs/PASS_20_RUEDA_PELTRE_ESTANO_BRUMA_ESCUCHA.md` — rueda, tiempo, controles, Peltre, frascos, Estaño, escucha, noche de bruma; auditoría, pruebas, protocolo manual.
- `docs/PASS_19_PELTRE.md` — base del Peltre (superado en controles y frascos por Pass 20).
- `docs/PASS_18_CIUDAD_RENDIMIENTO.md` — ciudad, calidad, opciones, benchmark.
- `docs/PASS_17_APUNTADO_HIBRIDO.md`, `docs/PASS_16_FLOTACION_LINEAS_IMAN.md`, `docs/PASS_15_CAMARA_PODERES_ARTE.md` — Acero/Hierro, apuntado, flotación, cámara.
- `docs/CURRENT_ALLOMANCY_SPEC.md` — contratos base de Acero/Hierro/targeting (de Pass 13; su cabecera Pass 22 manda sobre lo antiguo).

## Investigación externa
- Paquete `Mistborn_P04_Entrega_v1.26` (fuera del proyecto): P-06 percepción, P-07 Peltre, P-09 rueda. Analiza otro árbol de código (PR137/PR138): se usan sus contratos, no sus rutas.

## Histórico (no vigente)
- `docs/` de Pass 05–14, `MISTBORN_PASS_0x/1x_VALIDATION_REPORT.md`, `PERFORMANCE_*` — conservados como registro.
