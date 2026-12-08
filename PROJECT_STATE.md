# Estado activo del proyecto — Pass 22

- **Build:** `MISTBORN_004_PASS_022_BETA_FEEDBACK` · versión `0.1.0-pass22` · Godot 4.7.2.
- **Escena principal:** `scenes/luthadel.tscn` (ciudad de Pass 18). Distrito antiguo de pruebas: `scenes/traversal_test.tscn`.
- **Renderer por defecto:** Compatibility (OpenGL 3). F8 reinicia en Forward+.
- **Ambiente por defecto:** Noche de bruma (F10 alterna con Atardecer de ceniza).

## Sistemas vigentes
| Sistema | Estado | Documento |
|---|---|---|
| Acero / Hierro / Coin Jump / targeting / Visión / Foco | implementado, probado | `docs/CURRENT_ALLOMANCY_SPEC.md`, `docs/PASS_15..17_*.md` |
| Ciudad, calidad, opciones, benchmark | implementado, probado | `docs/PASS_18_CIUDAD_RENDIMIENTO.md` |
| Reservas de los 8 metales | implementado; Zinc/Latón/Cobre/Bronce sin poder | `docs/PASS_20_…md` §4 |
| Rueda de metales y V/Ctrl contextuales | implementado, probado | `docs/PASS_20_…md` §2–4 |
| Autoridad temporal única (leases) | implementado, probado | `docs/PASS_20_…md` §3 |
| Peltre completo, vida, al límite, arrastre | implementado, probado (sin combate) | `docs/PASS_20_…md` §5 |
| Física «arcade» (salto 2 m, gravedad 15, fuerza ×2,6), Peltre instintivo al aterrizar | implementado, probado; tacto sin probar a mano | `docs/PASS_22_FEEDBACK_BETA.md` |
| Agarre a paredes y salto desde la pared | implementado, probado; sin animación | `docs/PASS_22_FEEDBACK_BETA.md` |
| Coin Jump apuntable con WASD | implementado, probado | `docs/PASS_22_FEEDBACK_BETA.md` |
| Frascos (cargas) y refugios | implementado, probado | `docs/PASS_20_…md` §6 |
| Estaño visual y siluetas #008CFF (sin avivado; contorno también a la vista) | implementado, probado | `docs/PASS_22_FEEDBACK_BETA.md` |
| Escucha (bus acústico) y entidades de prueba | implementado, probado | `docs/PASS_20_…md` §8 |
| Guardias: vista, oído, alarma, persecución, golpe, búsqueda, indicadores | implementado, probado; sin navmesh, sin derribos, equilibrio sin probar a mano | `docs/PASS_21_GUARDIAS_SIGILO.md` |
| Noche de bruma | implementado, probado; coste en HD 620 sin medir | `docs/PASS_20_…md` §9 |
| Ataques del jugador, Acero/Hierro sobre el metal de los guardias, navmesh, Zinc/Latón/Cobre/Bronce | no existe | — |

## Validación vigente (Godot 4.7.2, ejecutada)
Player Core 51/51 · Traversal Feel 22/22 · Pass 16–17 12/12 · Pass 18 14/14 · Pass 19 19/19 · Pass 20 sistemas 56/56 · Pass 20 ciudad 14/14 · Pass 21 guardias 22/22 · Pass 21 ciudad 6/6 · **Pass 22 feedback 18/18**.
Sin medir: FPS en la HD 620 (usar F9), sensación con teclado y ratón, audio en altavoces.

## Decisiones pendientes del usuario
1. Atardecer: ¿tonemapper lineal para que el Estaño sea #008CFF exacto también ahí?
2. DEC-020: ¿quitar la ceniza también del Atardecer?
3. Orden de los siguientes metales (ya hay guardias con IA para Zinc/Latón).
4. ¿Acero/Hierro sobre el metal de los guardias (casco, porra) como siguiente paso?
5. Pass 22: ¿la muerte por caída (sin Peltre) debería devolverte al último suelo seguro en vez de al refugio?
6. Pass 22: ¿el Coin Jump se inclina con WASD (como ahora) o con la cámara?

Historial completo de pases: `CHANGELOG.md`. Estados de pases anteriores: documentos `docs/PASS_*` y `MISTBORN_PASS_*_VALIDATION_REPORT.md` (históricos).
