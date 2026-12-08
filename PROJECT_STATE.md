# Estado activo del proyecto — Pass 25

- **Build:** `MISTBORN_004_PASS_025_BETA_FEEDBACK` · versión `0.1.0-pass25` · Godot 4.7.2.
- **Escena principal:** `scenes/luthadel.tscn` (ciudad de Pass 18). Distrito antiguo de pruebas: `scenes/traversal_test.tscn`.
- **Renderer por defecto:** Compatibility (OpenGL 3). F8 reinicia en Forward+.
- **Ambiente por defecto:** Noche de bruma (F10 alterna con Atardecer de ceniza).

## Sistemas vigentes
| Sistema | Estado | Documento |
|---|---|---|
| Pass 25, feedback del beta tester: gravedad 15, salto 2 m, vuelo 9 m/s², fuerza ×1,86, 4 de daño por m/s de caída, agarre a pared, Estaño quemado = bruma despejada y contornos a la vista, moneda rápida contra el empuje | implementado, probado en Godot 4.7.2 (15 suites, 299 casos, 0 fallos); sin probar con una persona | `docs/PASS_25_FEEDBACK_BETA.md` |
| Pass 25: C agacharse, capa solo visual, moneda solo con Espacio×2, aterrizaje con moneda, NPC con filtro de color, tejados a saltitos, colisiones de tejados a dos aguas corregidas | implementado, probado en Godot 4.7.2 (16 suites, 279 casos, 0 fallos); sin probar con una persona; FPS de las chimeneas sin medir | `docs/PASS_25_CONTROLES_NPC_TEJADOS.md` |
| Biblia S-PE/S-ES (Pass 24): aterrizaje con Z a tiempo, salto cargado, fatiga y arrastre visibles, aturdimiento del Estaño por luz y ruido | implementado, probado en Godot 4.7.2 (7/7; regresión 15 suites, 276 casos, 0 fallos) y con capturas; sin probar con una persona | `docs/PASS_24_BIBLIA_PELTRE_ESTANO.md` |
| Biblia S-AC/S-CAM (Pass 23): intent sin inclinación, Empujar abajo con Espacio, TÚ/METAL, cámara, tacto, previsualización, capa | implementado, probado en Godot 4.7.2 (12 suites, 269 casos, 0 fallos) y con capturas; poses/capa del GLB sin ver; sin probar con una persona | `docs/PASS_23_BIBLIA_ACERO_HIERRO.md` |
| Acero / Hierro / Coin Jump / targeting / Visión / Foco | implementado, probado | `docs/CURRENT_ALLOMANCY_SPEC.md` (cabecera Pass 22), `docs/PASS_15..17_*.md` |
| Apuntado único (Acero intención + «Q · ESTE», Hierro retícula, clic izq./der.), rearme Q/E, alcance 35→42 m | implementado, probado; sensación sin probar a mano | `docs/PASS_22_MOVIMIENTO_RENDIMIENTO.md` §2, §5 |
| Caídas: moneda de frenado, Reflejo de Peltre, límite 70, aviso de impacto | implementado, probado; equilibrio sin probar a mano. Pass 25: daño y alturas nuevos, el límite de 70 ya no se alcanza | `docs/PASS_22_…md` §3, `docs/PASS_25_FEEDBACK_BETA.md` |
| Cornisa con poderes activos, llegada de Hierro con subida | implementado, probado | `docs/PASS_22_…md` §4 |
| Ciudad, calidad, opciones, benchmark | implementado, probado; presets, VSync, resolución dinámica y F9 rehechos en Pass 22 | `docs/PASS_18_CIUDAD_RENDIMIENTO.md`, `docs/PASS_22_…md` §1, §8 |
| Reservas de los 8 metales | implementado; Zinc/Latón/Cobre/Bronce sin poder | `docs/PASS_20_…md` §4 |
| Rueda de metales y V/Ctrl contextuales | implementado, probado | `docs/PASS_20_…md` §2–4 |
| Autoridad temporal única (leases) | implementado, probado | `docs/PASS_20_…md` §3 |
| Peltre completo, vida, al límite, arrastre | implementado, probado (sin combate) | `docs/PASS_20_…md` §5 |
| Frascos (cargas) y refugios | implementado, probado | `docs/PASS_20_…md` §6 |
| Estaño visual y siluetas #008CFF | implementado, probado. Pass 25: quemar = bruma ×0,07 y contornos a 75 m, también a la vista. Desde el 2026-12-08: quemar ×0,35, avivar ×0,07. Después, el mismo día: sin avivar; quemar = bruma ×0,07, siluetas 110 m, oído ×2,4 | `docs/PASS_20_…md` §7, `docs/PASS_25_FEEDBACK_BETA.md`, `docs/MOVIMIENTO_DINAMICO_2026-12-08.md` |
| Escucha (bus acústico) y entidades de prueba | implementado, probado | `docs/PASS_20_…md` §8 |
| Guardias: vista, oído, alarma, persecución, golpe, búsqueda, indicadores | implementado, probado; sin navmesh, sin derribos, equilibrio sin probar a mano | `docs/PASS_21_GUARDIAS_SIGILO.md` |
| Noche de bruma | implementado, probado; coste en HD 620 sin medir | `docs/PASS_20_…md` §9 |
| Tutorial: 8 lecciones + prueba cronometrada, entrada por T / Esc, progreso guardado | implementado; completado por bot con entradas reales; sin probar con una persona | `docs/TUTORIAL.md` |
| Acero/Hierro sobre la armadura de los guardias (S-AC-07): empujar derriba, tirar arrastra, contra una pared te mueves tú | implementado, probado (5/5); sin probar con una persona; desarme pendiente | `docs/AUDITORIA_2026-12-08.md` |
| Auditoría y números medidos; HUD más legible, aviso IMPACTO al final de la caída, ficha F1 en tres bloques, opción «Caída rápida en vuelo», integración continua, `character.glb` instalado | implementado, probado | `docs/AUDITORIA_2026-12-08.md`, `docs/AUDITORIA_NUMEROS_2026-12-08.md` |
| Investigación de gravedad y números: el salto cae ×1,5 (sube igual), en vuelo se cae con gravedad completa sin metal, Espacio mantenido sube como mucho a 15 m/s, Estaño quemando = bruma ×0,35 | implementado, probado (6/6 y regresión); sin probar con una persona | `docs/INVESTIGACION_GRAVEDAD_2026-12-08.md` |
| Menos flotación y moneda como disparo (director): salto de 1,80 m que cae ×2, en vuelo sin metal gravedad completa también al subir, salto con moneda que lanza al instante a 12 m/s con 7 m/s horizontales fijos, aterrizaje sin patinar, Espacio×2 = disparo instantáneo (moneda en el suelo al momento; desaparece al soltar) | implementado, probado (11/11 y regresión); sin probar con una persona | `docs/MENOS_FLOTACION_MONEDA_DISPARO_2026-12-08.md` |
| Alomancia dinámica (director): golpe al empezar Q, E y la moneda; empuje que se agota; Q mantenida encadena en arcos (engancha al caer); sobre metal debajo el golpe va recto arriba (trípode: sube y se equilibra arriba); Hierro llega sin vaivén; salto con moneda sin jetpack (tope ~19 m); Espacio×2 en el aire = rebote; gravedad completa en vuelo; Estaño sin avivar (quemar = avivar de antes); tutorial reajustado | implementado, probado (sonda, 11/11, tutorial 14/14, regresión); sin probar con una persona | `docs/MOVIMIENTO_DINAMICO_2026-12-08.md` |
| Ataques del jugador (S-PE-04), cargar cuerpos, cazadores de alománticos, desarme, navmesh, Zinc/Latón/Cobre/Bronce | no existe | — |

## Validación vigente (Godot 4.7.2, ejecutada)
Pass 25 feedback 20/20 · Ciudad a saltitos 3/3 · Biblia Peltre/Estaño 7/7 · Biblia Acero/Hierro 12/12 · Tutorial 14/14 · Pass 22 32/32 · Player Core 46/46 · Traversal Feel 22/22 · Pass 16–17 12/12 · Pass 18 14/14 · Pass 19 19/19 · Pass 20 sistemas 56/56 · Pass 20 ciudad 14/14 · Pass 21 guardias 22/22 · Pass 21 ciudad 6/6 · Guardias y metal 5/5 · Gravedad y números 11/11. Regresión del 2026-12-08: 19 suites, 0 fallos.
Player Core pasa de 51 a 46 porque se retiraron 5 pruebas del código eliminado en Pass 22.
Sin medir: FPS en la HD 620 (usar F9), sensación con teclado y ratón, audio en altavoces.

## Decisiones pendientes del usuario
1. Atardecer: ¿tonemapper lineal para que el Estaño sea #008CFF exacto también ahí?
2. DEC-020: ¿quitar la ceniza también del Atardecer?
3. Orden de los siguientes metales (ya hay guardias con IA para Zinc/Latón).
4. Hecho el 2026-12-08 (empujar y tirar de la armadura). Falta decidir el desarme: ¿tirar solo de la porra?
5. Pass 22: tras jugar, ¿el Reflejo de Peltre sigue activado por defecto? ¿Basta 0,1 s de retícula quieta para «Q · ESTE», o hace falta más para que no salte en vuelo?
6. Pass 22: con los números de F9 (línea «Límite»), ¿se optimiza la CPU o la GPU en la siguiente pasada?
7. Hecho el 2026-12-08 (director): avivar el Estaño quitado (`docs/MOVIMIENTO_DINAMICO_2026-12-08.md`).
8. Hecho el 2026-12-08: gravedad completa en vuelo siempre; las cadenas del tutorial se reajustaron (`docs/MOVIMIENTO_DINAMICO_2026-12-08.md`).
9. Feedback beta: con 4 de daño por m/s, el límite de 70 ya no se alcanza. ¿Se deja así?
10. Feedback beta: el bot de la prueba cronometrada pasa de 21,3 s (oro) a 26,8 s (plata); con la caída rápida, 24,3 s; con menos flotación, 25,1 s. El oro (22 s) estaba calibrado con el bot. ¿Se recalibra?
11. Sustituido el mismo día: quemar Estaño = bruma ×0,07 y sin avivar (ver 16).
12. Sustituido el mismo día: la gravedad del vuelo es siempre completa y la opción «Vuelo sin flotar» ya no sale en Opciones.
13. Sustituido el mismo día: el tope de 15 m/s de Espacio ya no existe; el salto con moneda es un golpe con apoyo que se apaga (ver 15).
14. Tras jugarlo: ¿los valores de la moneda-disparo y del salto son los buenos? Horizontal 7 m/s, aterrizaje 5,5 m/s, salto 1,80 m (`docs/MENOS_FLOTACION_MONEDA_DISPARO_2026-12-08.md`). El lanzamiento de 12 m/s lo sustituye el golpe de 21 m/s (`docs/MOVIMIENTO_DINAMICO_2026-12-08.md`).
15. Tras jugarlo: ¿los golpes (Q 15, moneda 21, rebote 15, E 12 m/s), los 0,8 s de empuje de Q y el segundo de apoyo de Espacio son los buenos? ¿Q mantenida debe esperar a caer para enganchar el siguiente metal? (`docs/MOVIMIENTO_DINAMICO_2026-12-08.md`).
16. Estaño: se ha leído «quemar = lo que daba avivar». Si querías «quitar avivar y dejar quemar como estaba»: `mist_density_burning` 0.35, `silhouette_range_burning` 75, `hearing_burning` 1.6.

Historial completo de pases: `CHANGELOG.md`. Estados de pases anteriores: documentos `docs/PASS_*` y `docs/historico/` (históricos). Qué documento manda en cada tema: `CURRENT_DOCUMENTATION_INDEX.md`.
