> **Cabecera Pass 25 (manda sobre todas las de abajo).** La moneda vuelve a ser siempre Espacio×2: salta y vuelve a pulsar = salto con moneda; cayendo = frena; justo al tocar suelo = aterrizaje sin daño. Agacharse = C. Fuerza: `HERO_STRENGTH = 2.60` en `scripts/allomancy/allomantic_force_model.gd` (Pass 25, ×1,86); el 1,40 de más abajo es histórico. Alcance: se adquiere a 35 m y un impulso en marcha sigue hasta 42 m (`HOLD_RANGE`, Pass 22). Gravedad 15 m/s². Detalle: `docs/PASS_25_CONTROLES_NPC_TEJADOS.md` y `docs/PASS_25_FEEDBACK_BETA.md`. Las cabeceras y secciones de abajo se conservan como historia; donde choquen, manda esta.

> **Cabecera Pass 23 (manda sobre Pass 22).** Con `Player.bible_controls = true` (por defecto), el intent de Acero usa el yaw de la cámara + WASD con elevación fija. La inclinación de la cámara solo influye ±15°. Espacio mantenido en el aire = Empujar abajo: el metal anclado de debajo; si no hay, una moneda. Saltar y mantener = salto con moneda. **El doble toque Espacio×2 ya no existe.** Detalle en `docs/PASS_23_BIBLIA_ACERO_HIERRO.md`. Ejecutado en Godot 4.7.2 (B1–B12 12/12).
>
> **Cabecera Pass 22 (manda sobre lo que se contradiga más abajo).** Detalle en `docs/PASS_22_MOVIMIENTO_RENDIMIENTO.md`.
> - **Alcance:** una acción empieza a ≤ 35 m; una acción en marcha sigue hasta 42 m (`HOLD_RANGE`), con la fuerza bajando suave entre 35 y 42 m.
> - **Rearme con la tecla mantenida** (enmienda a «Sólo una nueva pulsación puede adquirir otro objetivo»): cuando el impulso de Q/E termina y la tecla sigue pulsada, se busca otro metal cada 0,1 s, excluyendo el anterior durante 0,6 s. Mientras un impulso está activo el objetivo sigue fijo. Tras una subida a cornisa no hay rearme hasta soltar.
> - **Apuntado único:** Acero por intención; Hierro por retícula. Los modos RETÍCULA y DIRECCIÓN y la tecla F2 ya no existen.
>   - Selección explícita de Acero «Q · ESTE»: retícula quieta 0,1 s sobre un metal pesado. Solo cuenta para pulsaciones nuevas.
>   - Clic izquierdo = Acero y clic derecho = Hierro, además de Q/E.
> - **Hierro:** siempre tirón radial puro. El impulso cuadrático del cono superior, el suavizado de llegada y la asistencia de llegada a farolas se eliminaron. A ≤ 2,6 m de un anclaje con superficie encima, el tirón termina con una subida de cornisa.
> - **Física:** la rama de Pass 14 (tope de caída asistida `allomantic_max_fall_speed`, giro aéreo por rotación) se eliminó; rige la física de vuelo de Pass 15 (gravedad de vuelo, arrastre cuadrático y control aéreo por fuerza, 17 m/s²). Las secciones de Pass 10 y Pass 14 sobre esos valores son históricas.
> - **Caídas:** moneda de frenado (Espacio en el aire, a más de 2,6 m del suelo), Reflejo de Peltre, daño limitado a 70 salvo caídas extremas y aviso de impacto.

> **Cabecera Pass 20.** Los contratos de Acero, Hierro, targeting, Coin Jump y Visión de este documento siguen vigentes. Cambios posteriores: Ctrl es el Foco **solo** con Acero/Hierro elegidos y V es la Visión **solo** con Acero/Hierro elegidos (`docs/PASS_20_RUEDA_PELTRE_ESTANO_BRUMA_ESCUCHA.md` §2). El Foco es un lease del controlador de tiempo (§3). Los valores del Foco en este texto son de Pass 13; los vigentes son los de Pass 15 (mundo ×0,05, jugador ×0,14).

# MISTBORN — CURRENT ALLOMANCY SPEC

## Autoridad espacial
Toda acción alomántica usa una esfera de **35 m de radio** centrada en el jugador. Steel, Iron, la interacción especial Steel+Coin y las líneas activas respetan esta misma autoridad.

## Fuerza
- Base: **1450 N**.
- Hero strength: **1.40** (shared tuning value; 16.7% above the previous build).
- Techo de traversal: **34 m/s**.
- Steel, Iron y la interacción especial Steel+Coin usan la misma autoridad de potencia; la última no constituye un tercer sistema de locomoción.

## Steel / Iron
- Q/E son mantenibles desde la primera pulsación.
- Q deja de estar activo en cuanto el punto de acción físico del objetivo supera el alcance real compartido de 35 m; la validación de rango usa el mismo origen y punto que el resolver de fuerza. No se mantiene la asistencia de caída cuando el resolver ya no aplica fuerza.
- El primer frame válido fija un único objetivo.
- Mientras la tecla permanezca pulsada, la interacción continúa sobre ese mismo objetivo.
- Soltar termina.
- Sólo una nueva pulsación puede adquirir otro objetivo. *(Pass 22: o el rearme con la tecla mantenida cuando el impulso anterior ya terminó; ver cabecera.)*
- En una nueva pulsación, el objetivo usado inmediatamente antes se excluye si existe otra alternativa válida, incluso si WASD (por ejemplo W) sigue mantenido; si no existe otra alternativa, puede reutilizarse como respaldo.
- La cámara sigue bajo control del jugador; no hay auto-yaw hacia el objetivo.

- El playground principal incluye un anclaje trasero de prueba dentro de 35 m para validar un Steel hacia delante desde el spawn.

## Cono de uso
- La adquisición direccional de traversal usa un cono **horizontal de 80° de medio ángulo** centrado en la dirección deseada del jugador.
- Con WASD activo en aire, Steel/Iron pueden seleccionar objetivos fuera de cámara, incluso detrás del personaje, siempre que la **reacción horizontal** del objetivo coincida con la dirección deseada.
- La cámara no es una barrera de adquisición en traversal direccional: sólo funciona como criterio secundario de legibilidad cuando varios objetivos tienen una alineación comparable.
- No aplica a Allomantic Sight.
- No rompe una interacción ya fijada.

## Targeting de traversal
1. **Restricción absoluta de dirección:** si la reacción horizontal lleva al jugador hacia atrás respecto al input, el objetivo queda descartado por completo.
2. **Prioridad direccional horizontal:** entre candidatos válidos, se maximiza exclusivamente la alineación entre la dirección horizontal deseada y la reacción horizontal del objetivo. Altura, reacción vertical y `velocity.y` no participan.
3. **Cámara como desempate:** la posición en pantalla puede romper empates o diferencias pequeñas, pero nunca compensa una peor alineación horizontal.
3. Legibilidad, distancia y desempates posteriores.

El mismo selector gobierna adquisición aérea, recuperación y selección manual.

## Masa y soporte
La respuesta se reparte según la masa efectiva del jugador y del objetivo. Un objetivo ligero libre recibe la mayor respuesta. Si está bloqueado por un soporte más pesado, la masa efectiva del soporte domina la interacción y sólo se bloquea la componente que realmente penetra en la superficie; esto permite, por ejemplo, atraer horizontalmente una moneda apoyada en el suelo.

## Farolas
Las farolas principales son aproximadamente 7.9 m de alto. Sólo `AllomanticTip` es targetable/alomántico. El resto de la estructura no aparece como objetivo independiente.

## Steel + Coin — interacción especial
- `Space` = salto normal.
- Segunda pulsación de `Space` dentro de la ventana de seguimiento = interacción especial de Steel.
- La segunda pulsación no activa una mecánica de movimiento independiente y no requiere `Q`.
- Steel crea una moneda alrededor del pecho del jugador, sin usar la dirección de apuntado.
- Después de Space×2, Steel sostiene la fuerza hacia abajo sobre la moneda en cada frame de física **mientras la segunda pulsación de Space siga mantenida**.
- Soltar Space corta la fuerza en el siguiente tick físico, igual que soltar Q termina un Steelpush normal. La moneda conserva su velocidad y sigue cayendo como cuerpo físico; no se congela ni se recoge al cancelar la fuerza.
- Para llegar al suelo antes, la moneda de esta interacción usa `gravity_scale = 3.0` durante la caída especial. No cambia la fuerza alomántica compartida (1450 N × 1.40), las reglas de masa, la dirección del Steelpush, el alcance de 35 m ni la gravedad de las monedas normales. Al confirmar contacto con el suelo o cancelar el proyectil, la gravedad vuelve a 1.0.
- El resolver compartido no cuenta el suelo como soporte hasta que el cuerpo objetivo confirma contacto físico real.
- Tras el contacto físico confirmado, el mismo resolver de Steel normal calcula la cadena de soporte y decide si la respuesta recae sobre la moneda o el jugador. Si el suelo bloquea la moneda, la fuerza ascendente sobre el jugador sigue aplicándose en cada frame mientras Space siga mantenido y el objetivo se mantenga dentro del alcance compartido.
- No hay límite de 0.78 s tras el contacto ni velocidad vertical manual del jugador. Un nuevo Space×2 inicia otra interacción fijada y termina la anterior.

## Líneas alománticas
- Existe un único renderer compartido por Allomantic Sight, Steel, Iron y la interacción especial Steel+Coin.
- Q/E no crean una línea visual secundaria: el objetivo activo usa exactamente la misma familia visual de Sight y ocupa un único enlace promovido.
- Nacen del centro/cintura del personaje (`get_allomantic_origin()`) y terminan en el objetivo.
- El origen y los objetivos se siguen mediante suavizado temporal por frame; la frecuencia de actualización lógica de candidatos no se refleja como saltos visuales.
- Los endpoints se actualizan visualmente cada frame mediante interpolación temporal; la selección lógica puede refrescarse a menor frecuencia sin hacer que la línea salte.
- La geometría permanece recta y estable, con orientación independiente de la cámara.
- El objetivo activo se prioriza mediante contraste/emisión, no mediante una línea más gruesa. Las demás líneas usan anchura, alpha y emisión menores para quedar discretas.
- El enlace desaparece al superar 35 m.
- El shader es temporalmente estable: no usa parpadeo, agujeros, turbulencia ni pulsación de alpha.

## Retícula
- Retícula central discreta, pequeña y estable.
- No crea targeting propio ni líneas alománticas adicionales.
- Sirve sólo como referencia visual del centro de apuntado.

## Allomantic Sight
Sight es una capa perceptual independiente. No hereda el cono de uso Steel/Iron.

- Retícula central discreta: brackets pequeños + punto central, siempre visible; no interactúa con el input ni crea targeting propio.


### Movimiento — estado vigente
Steel conserva la velocidad previa al iniciar una interacción y aplica el Steelpush sostenido desde el primer tick físico válido, incluso si el jugador está descendiendo. No hay una fase separada que frene la caída hasta cero ni una pausa antes de aplicar la fuerza: la fuerza real de Steel y la gravedad actúan dentro del mismo arco. Mientras Steel sigue activo y el jugador desciende, permanece la asistencia de caída existente (`allomantic_fall_gravity_scale = 0.24`, límite descendente `7.5 m/s`); esos parámetros no se modifican en la corrección de recuperación.

#### Iron — atracción radial continua
Al pulsar E, Iron adquiere y fija un único objetivo para esa pulsación. Mientras E siga mantenido, la dirección de la reacción sobre el jugador se recalcula cada tick físico desde el origen alomántico actual hacia el punto metálico actual del objetivo. La dirección se pasa explícitamente al resolver compartido, sin sesgo vertical especial al estar en el suelo: el pull sigue la línea actual entre jugador y metal. No existe longitud de cuerda, tensión elástica ni corrección de trayectoria. Iron aplica fuerza sobre la velocidad existente, sin proyectarla ni reemplazarla. La gravedad permanece activa y el control aéreo ordinario sigue disponible; fuerza radial + inercia + gravedad producen trayectorias curvas y permiten pasar de largo si el momentum lo permite. El objetivo no cambia automáticamente durante la misma pulsación. Al soltar E se corta la fuerza, se conserva la velocidad alcanzada y durante una ventana breve (`0.14 s` por defecto) se protege la dirección horizontal de ese momentum del control aéreo ordinario. No existe frenado automático al soltar. El multiplicador adicional del cono superior se encuentra desactivado por defecto (`quadratic_propulsion_boost = 0.0`); la ayuda contextual de aterrizaje en farolas es una asistencia separada de diseño.


## Steel + Coin — same sustained Steelpush, different start
`Q` starts a sustained Steelpush on the selected fixed target. `Space×2` starts the same interaction on a newly spawned coin, with the initial force locked strictly downward. Both use `MistbornSteelController._apply_sustained_steelpush()` and the same `MistbornTargetable.apply_allomantic_interaction()` resolver each physics tick. The shared target resolver checks actual physical ground contact before allowing a target to inherit floor support; after contact, the normal mass/support resolver applies unchanged. There is no 0.78 s timer or direct player-velocity boost. A fresh Space×2 replaces the previous active Coin Steelpush; the old coin remains physical. Both obey the shared 35 m range and the same force/mass authority. See `docs/historico/STEEL_COIN_SHARED_STEELPUSH_001.md`.

## Iron Lamp Arrival / Perch
*(Pass 22: the optional lamp-arrival guidance described here was removed; arrival is now the ledge-mantle climb, see header.)*
Tall lamp tips and sufficiently broad static metal anchors are mountable traversal targets; narrow rails, coins and characters are not. The contextual lamp-arrival guidance remains available as an Inspector experiment but is disabled by default. Under the default canonical radial-pull configuration, Iron does not take over to steer the player onto a perch; the player must use radial forces, carried momentum and physical collision to land. If the optional assist is enabled, it guides outside/above the pole/head before settling onto the physical top, without positional teleport.


### Iron upper-cone quadratic assist — optional experiment (removed in Pass 22)
The upper-cone quadratic multiplier remains available as a game-feel experiment, but its default Inspector value is `quadratic_propulsion_boost = 0.0`. At that default, every direction receives multiplier `1.0`; no upward propulsion bonus is active. Setting a positive boost manually enables the optional quadratic magnitude adjustment without changing the canonical radial force direction or target lock.


## Pass 04 — acero, Sight y lectura de movimiento

### Steel
- `vertical_assist_strength` tiene valor por defecto `0.0`. No debe sesgarse la dirección de reacción en el contrato base; el parámetro permanece expuesto en Inspector para experimentos explícitos.
- Adquisición, fuerza compartida, target lock y control de cámara permanecen bajo el contrato existente.

### Allomantic Sight
- El target seleccionado puede mostrar su distancia al origen alomántico en metros con un decimal.
- La distancia se refresca cada 0.05 s mientras Sight, soft lock o una interacción activa justifique mantener la información.
- Los previews no seleccionados no muestran etiquetas de distancia. La etiqueta se elimina cuando el target deja de ser el objetivo relevante.
- Es una ayuda perceptual; no altera prioridad, rango ni adquisición.

### Cámara dinámica
- FOV base: 70°; high-speed target: 86°; inicio de respuesta: 8 m/s; threshold completo predeterminado: 34 m/s. Usa magnitud 3D de velocidad.
- El encuadre permanece activo durante el planeo aéreo rápido después de soltar Q/E.
- Look-ahead de hasta 1.15 m a alta velocidad, basado en velocidad horizontal local. No modifica yaw/pitch, fuerza, target ni velocidad del jugador.

### Coin Jump — contacto geométrico
- La corrección del punto de impacto coloca el centro de la moneda fuera de la superficie según la distancia de soporte del cilindro (radio y grosor respecto a la normal), con margen numérico adicional.
- La orientación visual escoge un eje `up` no colineal con la normal para evitar `look_at()` degenerado en un impacto de suelo.
- El resolver y el gate de contacto físico real no cambian.

### Allomantic Focus — contrato activo Pass 13 (MANEUVER ASSIST)
- Input hold: mantener `Ctrl` activa Focus; soltarlo inicia la transición de salida. No es toggle.
- Los actores dinámicos registrados interpolan hacia `0.20×` (transición de `0.08 s`). `Engine.time_scale` permanece en `1.0`; Player, cámara, input y UI siguen a 1×.
- El jugador continúa moviéndose y cayendo. No se congela ni se restaura su posición o velocidad. Mientras desciende sin Steel/Iron activo, la gravedad descendente se escala a `0.45×`, la caída se limita a `8.5 m/s` y el steering aéreo aumenta a `1.80×`.
- Al soltar Ctrl permanece una ventana de asistencia de `0.55 s` de descenso, que sigue disponible si el jugador aún está ascendiendo. No hay impulso ascendente ni hover.
- La asistencia específica de Steel/Iron tiene precedencia: gravedad descendente `0.24×`, caída limitada a `7.5 m/s`.
- Q/E pueden previsualizar/adquirir anclaje durante Focus, pero no aplican fuerza hasta salir. Al entrar en Focus se suspende cualquier acción activa y se libera el target lock anterior sin borrar inercia. Al salir, la tecla Q/E mantenida ejecuta sobre el objetivo nuevo, si sigue siendo válido.
- Mantener `W + E + Ctrl` no debe bloquear el movimiento normal; la intención de targeting y el movimiento se procesan por separado.
- El objetivo preparado queda retenido aunque el retículo derive ligeramente, siempre que el anclaje siga siendo elegible, esté dentro de rango y conserve línea de visión. Una nueva selección válida reemplaza el anclaje; una invalidez física lo descarta.
- El cierre de acción es propiedad del poder que la inició. La rutina inactiva de Iron no puede borrar un objetivo de Steel ni la rutina de Steel puede cancelar un objetivo de Iron.
- `MistbornWorldTimeController` usa una escala temporal suave no nula y registra actores mediante `set_world_time_scale(float)`. Las monedas siguen moviéndose a tiempo escalado; no se congelan como RigidBody.
- **Límite actual:** monedas son los cuerpos dinámicos integrados en el distrito. Geometría y anclajes son estáticos; futuros NPC/enemigos/proyectiles deben implementar movimiento, AI, animación y timers a escala temporal.
- HUD/F3 debe indicar Focus activo, mundo ralentizado y asistencia de movimiento, nunca `WORLD PAUSED` o `PLAYER FROZEN`.

## Pass 05 — Allomantic Focus y Player Core (histórico; contrato restaurado y ampliado en Pass 13)
- Focus hold-to-focus en Ctrl; mundo dinámico a `0.20×` con transición de `0.08 s`.
- Player, cámara, input y UI permanecían en tiempo normal; `Engine.time_scale` no se modificaba.
- La moneda aplicaba tiempo escalado a velocidad, gravedad/fuerzas, damping e impulsos.
- Player Core reparado mediante fixtures deterministas y aserciones alineadas con la autoridad fija de targeting. Resultado de aquel pase: 35/35 PASS.
- La cámara lenta selectiva fue endurecida temporalmente en Pass 12 y restaurada con asistencia de maniobra ampliada en Pass 13.


## Pass 10 — intención direccional 3D y ayuda de control Focus

### Targeting dirigido por intención
En la adquisición inicial de Q/E, las entradas WASD se proyectan en el plano horizontal de la cámara y Space suma una componente `Vector3.UP`. El vector combinado se normaliza. Cada objetivo devuelve la dirección de reacción real del jugador: Steel en sentido opuesto al vector jugador→metal; Iron hacia el metal. La alineación entre reacción real e intención es el criterio primario de selección. Distancia/visibilidad/prioridad solo desempatan candidatos similares. Si no supera el umbral de alineación, no se adquiere objetivo ni se crea fuerza. El objetivo queda fijo hasta soltar Q/E.

### Focus y caída (Pass 10 histórico; reemplazado por Pass 13)
Focus requiere mantener Ctrl. El mundo dinámico registrado se interpola hacia 0.20× en 0.08 s. Player, cámara, UI e input siguen a 1× y `Engine.time_scale` permanece en 1.0. Mientras Focus está activo y el personaje desciende sin acción Steel/Iron activa, la gravedad descendente se multiplica por 0.55 y el control de dirección aérea por 1.65. No se añade velocidad vertical, salto, hover ni impulso. Durante Steel/Iron activos o sus ventanas de encadenamiento se usa la asistencia específica de traversal (gravedad 0.24×, velocidad de caída limitada a 7.5 m/s), que tiene precedencia sobre la ayuda general de Focus.

### Mapa de anclajes
El spawn incluye once placas metálicas físicas y rigging elevado. Su geometría permite que Steel obtenga una reacción ascendente al empujar desde placas inferiores y que Iron tire hacia estructuras superiores. Las estructuras son objetivos reales y colisionables; no generan impulsos por sí solas.


## Pass 14 — ajustes de feel de Hierro/Acero (suplementa lo anterior)
- **Tope de caída asistida:** `allomantic_max_fall_speed` (7.5 m/s) y `focus_max_fall_speed` (8.5 m/s) limitan sólo lo que la *gravedad* puede añadir; no recortan velocidad descendente producida por Steel/Iron. `legacy_hard_fall_clamp` restaura el recorte duro.
- **Techo de velocidad:** el techo de 34 m/s se mantiene, pero la fuerza alineada con la velocidad se desvanece suavemente desde `SOFT_CAP_START_SPEED` (26 m/s). Fuerzas que giran o se oponen al movimiento no se reducen. El recorte duro sigue como red de seguridad.
- **Control aéreo:** el giro es una rotación real, con inercia creciente por encima de `air_steer_inertia_start_speed`. Empujar contra la dirección de viaje (≥ `air_brake_angle_degrees` − 25°, rampa suave) frena a `air_brake_deceleration` en lugar de girar al jugador; no es un freno automático al soltar poderes.
- **Hierro:** el bloqueo de inercia al soltar E se cancela si un choque reduce la velocidad horizontal por debajo del 60% de la registrada al soltar. Suavizado de llegada experimental desactivado por defecto.
- **Steel+Coin:** la moneda del Space×2 nace con una velocidad inicial hacia abajo (`steel_coin_initial_drop_speed`); no cambia fuerza, masa, alcance ni gravedad de la moneda.
