# Player Core Repair — Pass 05

**Estado:** reparado en el harness de pruebas. Resultado actual: **35/35 PASS**.

## Diagnóstico

La suite anterior estaba en 21 PASS / 13 FAIL. La mayoría de esos fallos no demostraban 13 defectos independientes en el controlador: la batería combinaba fixtures de un barrio antiguo con la nueva ciudad de Luthadel, y algunas aserciones no correspondían al contrato de movimiento actual.

## Reparaciones por grupo

### 1. Fixtures de suelo y plataforma

Las pruebas antiguas colocaban al Player en `(0, 0, 108)` sin asegurar una superficie física debajo. El test de frenado medía desaceleración aérea y no frenado terrestre. Se añadieron una losa de suelo determinista y una plataforma elevada local para walk/sprint/braking/jump/coyote/jump buffer. Esto corrige el escenario de medición, no un valor arbitrario de aceleración del Player.

### 2. Fixtures de Allomancy y Luthadel

La ciudad reemplazó los objetos del barrio viejo (`Target_RoofAnchor_*`, `Target_Rail_W_00`, `LuthadelLamp_00`) y las pruebas aún los esperaban por nombre. La suite ahora crea fixtures explícitos y aislados con las propiedades de targeting, masa y soporte que necesita cada prueba. Así no depende de que una farola decorativa del mapa real tenga exactamente el nombre histórico del prototipo.

### 3. Targeting y cámara

Se corrigieron los puntos de prueba para que la adquisición use objetivos centrados en la cámara cuando la prueba pretende medir apuntado por retícula. Se conserva separada la prueba de selección direccional aérea. Las pruebas comprueban adquisición fija/autoridad compartida sin permitir que Focus altere la selección.

### 4. Convención de ejes y cono

La dirección de los vectores de prueba se alineó con la convención de Godot (`Vector3.FORWARD` apunta a -Z). El test usa tolerancia adecuada para productos escalares de coma flotante en el límite del cono.

### 5. Jump, coyote time y jump buffer

El reset de cada prueba limpia `_jump_buffer_left`, `_coyote_left`, `_was_on_floor`, `steel_coin_followup_window`, momentum grace y estado de Iron release para evitar que una interacción anterior contamine la siguiente. El jump-buffer se solicita dentro de su ventana real (160 ms), no antes de que el jugador pueda razonablemente almacenarlo. Coyote-time se mide después de salir de la plataforma y dentro de la gracia configurada.

### 6. Coin Jump

La prueba anterior exigía `_active` del Steelpush Q, aunque Coin Jump es una interacción especial dentro del mismo controlador y utiliza su propia lista de acciones. La aserción ahora verifica el estado `coin_active`/respuesta especial y que Coin use el mismo resolver Steel. La fuerza sobre el Player se mide en el tick de respuesta válido, no decenas de frames después cuando gravedad/aterrizaje ya alteraron la velocidad.

## Resultado

La suite completa termina con **35 PASS / 0 FAIL**. Se añadió la prueba `ALLOMANTIC_FOCUS_WORLD_TIME`, que comprueba la ralentización selectiva y la preservación de selección.

## Qué no significa un PASS

- No significa que caminar, saltar, Iron, Steel o Focus sean subjetivamente divertidos.
- No valida la sensación de fuerza ni el equilibrio de 1450 N × 1.40.
- No valida la cámara en hardware real.
- No valida NPC/enemigos ralentizados: no hay actores móviles de combate en el distrito actual.
- No certifica que el renderer dummy cierre sin fugas RID/ObjectDB.

Los resultados visuales y de feel requieren la lista manual de `docs/historico/PLAYTEST_VERIFICATION_PASS_05.md`.
