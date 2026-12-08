> **Vigencia (2026-12-08):** describe la build Pass 21. Donde choque con Pass 25 (`docs/PASS_25_CONTROLES_NPC_TEJADOS.md` y `docs/PASS_25_FEEDBACK_BETA.md`), manda Pass 25. Índice: `CURRENT_DOCUMENTATION_INDEX.md`.

# Pass 21 — Guardias y sigilo

Build `MISTBORN_004_PASS_021_GUARDS_STEALTH` · versión `0.1.0-pass21` · Godot 4.7.2.

Objetivo: que la escucha y el Estaño del Pass 20 tengan para qué servir. Primer adversario real, con el modelo de sigilo de *The Last of Us Part II* como referencia: percepción → sospecha → investigación → combate, con un medidor de detección visible.

## 1. Canon, diseño e implementación
- **Canon:** de noche la bruma vacía las calles; el Imperio Final tiene guardias y soldados. Un nacido de la bruma escapa por los tejados. Las personas normales no ven ni oyen la alomancia.
- **Diseño (decisión nuestra, no canon):** medidor de detección, estados, indicadores, que los guardias no puedan trepar, aturdir con una moneda rápida, reinicio al morir.
- **No hecho:** empujar o tirar del metal de los guardias con Acero/Hierro, armas a distancia, IA de grupo con flanqueo, navmesh.

## 2. El guardia (`scripts/ai/guard.gd`, `MistbornGuard`)
Hereda de la persona de prueba del Pass 20: el mismo cuerpo articulado, los mismos pasos y respiración en el bus de sonido y el mismo oído. Lleva uniforme oscuro, casco, porra y un farol en el cinto (emisivo, sin luz real, para no cargar la gráfica integrada).

**Medidor de detección (0–1).**
- **Vista**, a 10 Hz: cono nítido de 55° y periférico de 85° (al tercio de velocidad). Exige línea de visión al pecho o a la cabeza. La velocidad de llenado depende de la distancia y de lo visible que seas en ese momento.
- **Lo visible que eres** (`player_visibility`, compartido por todos los guardias cada frame):
  - Noche: 0,38. Atardecer: 1,0.
  - Una farola a menos de 10 m sube el valor hasta 1,0.
  - Agachado ×0,55, quieto ×0,8, corriendo ×1,25.
- **Alcance de la vista:** 26 m de noche y 38 m al atardecer, multiplicados por (0,45 + 0,55 × visibilidad). La bruma lo limita: los guardias no queman Estaño.
- **Oído:** usa el bus de sonido. Solo reciben la **posición estimada**, con error. Un ruido por sí solo nunca pasa de 0,85: el ruido hace investigar y solo verte provoca el combate.
- Reaccionan al jugador, a las monedas (tintineo) y a los objetos. Ignoran los ruidos de los civiles.

**Estados**
| Estado | Qué hace | Indicador |
|---|---|---|
| patrulla / pausa | recorre su ruta; los centinelas guardan su puesto mirando a un lado fijo | — |
| sospecha | se para y se gira hacia el punto | `?` blanco |
| investigación | camina hasta donde *cree* que fue el ruido | `?` naranja |
| búsqueda | registra la zona 12 s y luego vuelve a su puesto, más atento durante 30 s | `?` |
| combate | grita una alarma (sonido real, 42 m) y te persigue a 4,6 m/s | `!` rojo |
| aturdido | lo ha derribado una moneda rápida (1,2–3 s); luego investiga | — |

**Combate.**
- **Golpe:** se prepara 0,55 s, con el brazo alzado y visible. Si sales del alcance durante la preparación, falla. Hace 22 de daño, que el Peltre reduce; tiene 1,2 s de recarga.
- **Tejados:** si estás por encima de 2,5 m donde no puede llegar, se queda mirándote sin atacar. Cuando le sales de la vista, vuelve a buscar por la calle.
- **Persecución:** si te pierde de vista 2,5 s, va a buscarte a tu última posición conocida.
- **Alarma:** los guardias que la oyen acuden. Se propaga por el bus de sonido, no por telepatía.
- **Muerte:** al morir, todos los guardias vuelven a sus puestos y se calman.

**Movimiento.** No hay navmesh: avanza en línea recta, esquiva con rayos de bigote y, si se atasca, da un paso lateral. Basta para calles y obstáculos sueltos. No sabe encontrar caminos largos alrededor de manzanas enteras.

**Coste.** Los guardias a más de 90 m piensan y se mueven a 5 Hz (sin animación). Medido dentro de la propia física de los guardias, en este entorno: **0,20–0,25 ms por frame en total para los 8**. Sin medir en la HD 620.

## 3. Presentación
- **Indicadores de detección** (`scripts/ai/detection_hud.gd`): un arco en un anillo alrededor del centro de la pantalla apunta hacia cada guardia que está notando algo (arriba = delante, abajo = detrás). Se llena con su medidor: blanco, luego naranja, y rojo en combate. Los guardias que no han notado nada no aparecen, así que no es un radar.
- **Sobre la cabeza:** `?` o `!`, visibles a través de paredes solo mientras te está notando.
- **Escucha (F):** los guardias son emisores como los demás. Se oyen sus pasos, su respiración (más rápida en combate), los murmullos al investigar, el grito y el golpe.
- **Estaño:** los guardias están en `tin_detectable`, así que su silueta #008CFF incluye casco y porra.
- **Sonidos nuevos (procedurales, provisionales):** `guard_shout`, `guard_murmur`, `guard_swing`, `coin_clink` (`tools/gen_sfx.py`).
- **Opciones → Juego:** «Guardias en la ciudad» y «Indicadores de detección».

## 4. Monedas como herramienta de sigilo
- Una moneda que choca emite un tintineo (alcance de 8 a 20 m según la velocidad). Los guardias que lo oyen van a mirar: sirve para distraerlos.
- Una moneda rápida que alcanza a un guardia lo derriba unos segundos (`receive_coin_hit`). Las monedas ahora colisionan con la capa de personas (8).

## 5. En la ciudad
8 guardias: 6 patrullas (norte de la plaza, bulevar, avenida skaa, muelle, fundiciones y puerta) y 2 centinelas (oeste de la plaza y puerta). Ninguno patrulla encima de un refugio ni ve el punto de aparición. Las 13 personas de prueba del Pass 20 siguen siendo civiles.

## 6. Pruebas ejecutadas (Godot 4.7.2)
- `tests/pass21_guards_playtest.tscn`: **22/22**. Cubre:
  - vista delante, ceguera por detrás y paredes;
  - agacharse y la distancia, y la noche con bruma;
  - el ruido hace investigar pero no inicia el combate, y el guardia va a la posición estimada;
  - la moneda que distrae y la alarma que atrae a otros;
  - el golpe, su esquiva durante la preparación y el Peltre que lo atenúa;
  - el tejado inalcanzable, la búsqueda y la vuelta al puesto;
  - el aturdimiento por moneda y el reinicio al morir;
  - los indicadores, la `?`, la escucha y el Estaño;
  - la opción de desactivar los guardias y la patrulla que esquiva un pilar.
- `tests/pass21_city_guards.tscn`: **6/6**. Comprueba los 8 guardias en la ciudad, que siguen a nivel de calle, que las patrullas avanzan, que el punto de aparición queda tranquilo, que te detectan en la ciudad real y su coste.
- Regresión sin cambios: Player Core 51/51 · Traversal Feel 22/22 · Pass 17 12/12 · Pass 18 14/14 · Pass 19 19/19 · Pass 20 sistemas 56/56 · Pass 20 ciudad 14/14.
- Capturas: `tests/guard_screenshot_probe.tscn` (render por software).

## 7. Parcial o pendiente
- Sin navmesh: un guardia puede quedarse atascado detrás de una manzana si persigue a alguien que da un rodeo largo. En ese caso pasa a búsqueda.
- Los cuerpos son placeholders articulados, sin esqueleto ni animaciones de verdad.
- Sin muerte de guardias ni derribo en sigilo. El jugador solo puede esquivar, esconderse, distraer o aturdir.
- Acero y Hierro todavía no actúan sobre el metal de los guardias (casco y porra). Sería el siguiente paso más «Mistborn».
- El equilibrio (rangos, velocidades, daño) está sin probar a mano.

## 8. Prueba manual (10 minutos)
1. Noche de bruma. Ve por el bulevar hacia el norte desde la plaza. El guardia patrulla entre z −95 y −210.
2. Acércate por detrás agachado (Z) y comprueba que no te ve. Ponte de pie, corre y comprueba que te oye: aparece la `?` y el arco.
3. Ponte delante de él bajo una farola, luego en la oscuridad y luego agachado. El arco debería llenarse más rápido bajo la luz.
4. Deja que te vea (`!`). Aléjate durante la preparación del golpe y luego déjate pegar, con y sin Peltre.
5. Súbete a un tejado con Acero: debería quedarse mirándote. Vete por los tejados: debería pasar a búsqueda.
6. Lanza una moneda contra una pared cerca de él para distraerlo, y otra directa contra él para derribarlo.
7. Mantén F para seguir sus pasos a través de las paredes, y quema Estaño para ver su silueta.
8. Muere a propósito: todos deberían volver a sus puestos.
