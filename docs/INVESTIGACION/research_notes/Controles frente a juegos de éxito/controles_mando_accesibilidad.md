> **Nota de verificación (2026-12-09).** Corregido por `controles_verificacion.md`, que manda sobre este texto: la página de XAG en learn.microsoft.com es un archivo; la viva (docs.xbox.com) pide sensibilidad «a range of at least ± 50% of the default» por entrada analógica; la zona muerta 0,5 de Godot es la de las acciones del editor, mientras que `InputMap.add_action()` por código usa 0,2; en TLOU2 el alternar de escuchar y correr es «Briefly hold»; la nota de Dishonored 2 no prueba que la rueda ralentice el juego.

# Controles de mando, reasignación y accesibilidad — Mistborn (Godot 4.7)

Fecha: 2026-12-09. Solo investigación. Convención:
- **[V]** verificado: cita literal + URL abierta en esta sesión.
- **[S]** fuente secundaria vista solo como resumen de buscador (no cita literal fiable).
- **[M]** de memoria, sin verificar.
- **[403]** la web devolvió 403; no se esquivó → sin verificar.

Nota de método: WebFetch resume las páginas y recorta citas largas; las citas [V] son literales pero a veces fragmentos. La búsqueda web se agotó a mitad (límite de uso), por eso varias asignaciones de mando quedan [M].

---

## 1. Pautas de accesibilidad

### 1.1 Xbox Accessibility Guideline 107 (Input) [V]
URL: https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/107
(La página indica que es archivo; la versión viva está en https://docs.xbox.com/build/game-principles/accessibility/xag-deep-dives/xag-107-input . Índice general: XAG versión 3.2, "published on Jun 8, 2023" — https://learn.microsoft.com/en-us/gaming/accessibility/guidelines)

Objetivo: "ensure that a player can operate the gaming interface through input mechanisms of their choice."

Pautas de implementación relevantes (literales):
- Reasignación completa: "Players should be given the option to remap all of the controls within the game itself, regardless of platform-level remapping support that might be present. This includes remapping analog and digital controls, inverting both the x-axis and y-axis individually for each individual control stick, and the Esc key on PC games." / "This should ideally allow the player to assign an action to all potential game inputs, as opposed to simply swapping button assignments."
- Prompts coherentes: "When a player remaps a control within the game, the labelling of the new mapping is represented correctly across any hints, tips, tutorials, or controller map schemes."
- Analógico remapeable a digital: "All interface components should be fully operable with digital input—even if the primary mode of input is intended to be analog. ... if a player is using analog triggers for gas in a racing game, the game should work properly if the control is remapped to a digital control like the “A” button."
- Pulsación rápida / QTE: "Avoid introducing mechanics where a player is required to repeat or execute multiple keystrokes or button presses within a short period of time (like quick-time events (QTEs))." (Ejemplo: Gears 5 "Button Tap Challenges" = "press & hold" o "quick taps".)
- Mantener largo: "Avoid introducing mechanics where a key or button should be held down for an extended period before the input is registered."
- Simultáneas: "Avoid introducing mechanics where a player is required to press two buttons simultaneously to activate a function."
- Si no se puede evitar: "provide an alternative input option that is either less physically demanding or allow the player to bypass game events that require the use of using these mechanics". Ejemplo The Long Dark: "accessible interactions" "converts all press and hold actions into press actions".
- Dos sticks: "Games should not require the use of two analog sticks (or an analog stick and directional pad) to complete mechanics." / "if a click is required on that second stick, that input should be able to be remapped to another button." / D-pad para selección de objetos "should be able to be remapped to other unused buttons or activated through other means other than analog sticks (such as from a menu)."
- Teclado solo: "players should be able to access all controls needed to start the game, adjust settings, play the game, and exit ... using a keyboard alone."
- Sensibilidad: "An option to adjust sensitivity of analog controls individually should be provided at the game level. This includes ... thumb sticks, joysticks, triggers, racing wheels, and mouse movement" / "Players should be able to increase or decrease sensitivity by at least 50% of the default sensitivity."
- UI: "A UI should be navigable by using single, non-simultaneous key presses."
- Sección de fondo: duración — "if a player must continuously activate an input ... re-assigning “accelerate" to an input other than RT does not effectively eliminate the source of this barrier." Alternativas propuestas: "Control game speed", "Remappable actions" (remapear la acción, no el botón: si recoger = A+B, permitir asignarlo solo a X), "Toggles and “auto” holds".
- Pregunta de alcance: "Are there areas in your game where a player must press buttons quickly or hold them for prolonged periods of time (2-3 seconds or more)?"
- Doble pulsación: XAG 107 NO la prohíbe como tal; la menciona como alternativa válida a gestos multi-punto ("such as a tap, click, double-tap, double-click, long press (less than 3 seconds)"). Cae bajo "multiple keystrokes ... within a short period of time".
- Tiempo de pulsación ajustable: no aparece como pauta explícita en XAG 107 (lo cercano: evitar holds largos + toggles + controlar velocidad de juego).

Otros XAG relevantes: no abiertos en esta sesión (límite). [M] XAG 112 (UI focus/navegación), XAG 117 (dificultad/velocidad de juego) — sin verificar números/títulos.

### 1.2 Game Accessibility Guidelines [V]
Lista: https://gameaccessibilityguidelines.com/full-list/ — sección Motor:
- Basic: "Include an option to adjust the game speed"; "Include an option to adjust the sensitivity of controls"; "Ensure controls are as simple as possible, or provide a simpler alternative"; "Allow controls to be remapped / reconfigured"; "Ensure that all areas of the user interface can be accessed using the same input method as the gameplay".
- Intermediate: "Avoid / provide alternatives to requiring buttons to be held down"; "Avoid repeated inputs (button-mashing/quick time events)"; "Ensure that all key actions can be carried out by digital controls (pad / keys / presses)..."; "Ensure that multiple simultaneous actions (eg. click/drag or swipe) are not required..."; "Provide a macro system"; "Support more than one input device".
- Advanced: "Include a cool-down period (post acceptance delay) of 0.5 seconds between inputs"; "Do not make precise timing essential to gameplay – offer alternatives, actions that can be carried out while paused…"; "Provide very simple control schemes that are compatible with assistive technology devices, such as switch or eye tracking".

Detalle por página:
- https://gameaccessibilityguidelines.com/allow-controls-to-be-remapped-reconfigured/ (Basic): ayuda con hardware distinto, cita "an AZERTY keyboard or Japanese PlayStation controller"; recomienda presets + opción "custom"; la reasignación de sistema de consola es una "safety net", no sustituto; el remapeo dentro del juego permite actualizar prompts y mapas distintos por contexto (a pie / conduciendo). Mito de certificación TRC: "not true".
- https://gameaccessibilityguidelines.com/avoid-provide-alternatives-to-requiring-buttons-to-be-held-down/ (Intermediate): "Holding requires much greater motor ability than pressing, particularly on buttons that require more strength..." (menciona L3/R3); holds inevitables (gatillo de acelerar/disparo automático) vs. otros que pueden ser toggle (apuntar con mira) o automáticos (correr); "Playing using a toggle is marginally slower than holding/releasing, and automatic offers less control..." → ofrecer ajuste. Ejemplos: Battlefield 4, CS:GO, The Long Dark, Titanfall, Uncharted 4.
- https://gameaccessibilityguidelines.com/avoid-repeated-inputs-button-mashingquick-time-events/ (Intermediate): "If you can't avoid QTEs or button mashing actions, include a setting to simplify or skip/disable them." Cita de jugador: "It'd be nice to have an option to hold a button down instead." La página NO menciona doble pulsación.
- https://gameaccessibilityguidelines.com/ensure-that-multiple-simultaneous-actions-eg-clickdrag-or-swipe-are-not-required-and-included-only-as-a-supplementary-alternative-input-method/ : trata hold+dirección (drag/swipe), no combinaciones de botones: "combining the two into a drag or swipe multiples the issue"; "if you can, allow both."
- https://gameaccessibilityguidelines.com/include-an-option-to-adjust-the-sensitivity-of-controls/ (Basic): "There is no one-size-fits-all sensitivity level."; "Allow players to set it at game level, and offer a wide range of sensitivity."; reduce mareo. No menciona zonas muertas.

### 1.3 Implicaciones para los verbos de Mistborn
| Verbo actual | Riesgo según pautas | Mitigación barata |
|---|---|---|
| Saltar con doble pulsación + mantener | pulsaciones rápidas (XAG 107), hold | Separar acción "salto alto" remapeable a un botón propio; doble pulsación solo como atajo opcional |
| Empujar + atraer mantenidos a la vez | simultáneas + holds | Gatillos analógicos (natural en mando); opción toggle por metal; fuerza 0-1 vía get_action_strength |
| Apuntar mantenido + lanzar moneda | hold | Opción "Apuntar: mantener/alternar" (como TLOU2) |
| Foco de travesía mantenido | hold + timing | Toggle; además opción global de velocidad de juego (GAG Basic) |
| Escuchar mantener | hold | Toggle (TLOU2 "Listen mode: Hold/Toggle") |
| Correr | hold | Toggle / auto (TLOU2 "Sprinting") |
| Contraataque cuerpo a cuerpo | timing preciso | ventana ajustable o asistencia (GAG Advanced) |
| Rueda de metales | hold + stick | Rueda con pausa/ralentí y alternativa digital (cruceta/menú) |

---

## 2. Juegos de referencia

### The Last of Us Part II [V]
URL: https://www.playstation.com/en-us/games/the-last-of-us-part-ii/accessibility/
- "Customize controls": "Remap and fully customize all controls."
- "Controller orientation" (Default, Left, Right, Upside Down): "Select how you hold your controller..."
- "Left stick and right stick" (Default, Flipped While Aiming, Flipped Always).
- Hold/Toggle por acción: "Aiming mode", "Listen mode", "Sprinting", "Crafting", "Backpack weapon swap", "Hold breath mode" (este último por defecto Toggle).
- "Repeated button press" (Tap or Hold); "Melee combos" (Tap or Hold: mantener Cuadrado); "Bow firing" (Hold or Taps).
- "Lock-on aim" (Off, On, Auto-Target), "Lock-on strength" 1-10, "Arc-throw lock-on": "Automatically lock-on to enemy targets when |L2| aiming a throwable."
- "Slow motion" (Off, While Aiming, Toggle): "Reduces game speed when enabled."
- "Camera assist", "Auto pick-up", "Traversal assistance", "Skip puzzle option", "Enhanced dodge" ("Dodge with |L1|").
Blog: https://blog.playstation.com/2020/06/09/the-last-of-us-part-ii-accessibility-features-detailed/ — "more than 60 accessibility settings"; "full control customization ... remap every command to a different controller input, including touchpad swipes and controller shake"; "individual options to change every button hold into a toggle, and every rapid press into a hold."
Mapeo base (de la propia página): L2 apuntar (arrojable), L1 esquivar. [M] R2 disparar, R1 recargar/escuchar, L3 correr? — sin verificar (Listen en R1 [M]).

### Ghost of Tsushima [V parcial]
URL: https://www.gamepressure.com/ghost-of-tsushima/controls/z4d74e — solo pies de imagen (sin botón en texto): "Focused Hearing / Gestures", "Aim / Switch Ranged Weapons and Ammo", "Block", "Standoff", "Quickfire Weapon / Ghost Weapon", "Switch Stance or Quickfire / Ghost Weapon"... Opciones citadas allí: "Toggle Button Holds", "Simplified controls" (quita límites de tiempo), "Aim Assist".
[S] Guías vía buscador: L1 bloquear/parar, L2 apuntar (mantener L2 + cruceta = cambiar arma a distancia), R1 arma rápida, R2 disparar; mantener R2 + botón frontal = postura. Ralentí al cambiar postura: [M] sin verificar. Página oficial de accesibilidad en playstation.com: 404.

### Dishonored 2 [V parcial]
- Nota de parche oficial (https://bethesda.net/en-US/news/dishonored-2-update-custom-difficulty-and-mission-select): "Fixed a bug where the Weapon Wheel was not slowing the duration of Bend Time" → la rueda ralentiza el tiempo (indirecto pero oficial). También existe "controller configuration C" (esquemas de mando predefinidos).
- Acciones PC (gamepressure, sin teclas en texto): "Use Power/Weapon", "Block", "Quick Action wheel", "Lean", "Health Elixir", "Mana Elixir".
- [S] Blink "allows you to pause time as you choose your destination" (vía resumen de buscador; atribuido a videogamer.com).
- [M] Mando: LT poder (mano izquierda), RT espada, LB rueda, RB? — sin verificar. Prima: [403].

### Marvel's Spider-Man (Insomniac, 2018) [S/M]
- [S] Guía secundaria: "hold the R2 button to swing"; L1 seleccionar gadget, L2 apuntar, R1 disparar gadget, Triángulo telaraña; L2+R2 = zip a punto. StrategyWiki: [403]. Soporte Insomniac (opciones accesibilidad): [403].
- [M] Mantener L1 abre rueda de gadgets con ralentí — sin verificar.
- Patrón útil para Mistborn: verbo de travesía principal = mantener un gatillo; L2+R2 juntos = acción contextual (ojo: simultánea, XAG la desaconseja salvo alternativa).

### Horizon Zero Dawn [M, sin verificar]
- L2 apuntar, R2 disparar, R1 cuerpo a cuerpo ligero, mantener L1 = rueda de armas con cámara lenta; R3 Focus; Concentración (ralentí al apuntar) con R3 mientras apunta? StrategyWiki [403]; playstation.com y gamepressure 404.

### Assassin's Creed IV Black Flag, Batman Arkham Knight [M, sin verificar]
- AC IV (recuerdo): RT mantener = correr/parkour alto, A = parkour alto en esquema "high profile", LT apuntar (pistola), cruceta/LB rueda de armas con pausa. Batman AK: LT apuntar gadget, RT lanzar rápido; cruceta selecciona gadgets; LB+RB? No verificado; StrategyWiki [403].

### Patrón común (síntesis, [M] salvo lo citado arriba)
- Gatillos: LT apuntar (mantener), RT disparar/acción principal — confirmado en TLOU2 (L2 apuntar arrojable) y en Tsushima (pie "Aim").
- Bumpers: defensa/esquiva (TLOU2 L1 dodge, Tsushima "Block"), rueda/selección rápida.
- Frontales: saltar, agacharse/interactuar, ataque.
- Cruceta: objetos/consumibles rápidos.
- Clic stick: correr (L3), cámara/foco (R3) — GAG desaconseja holds en L3/R3.

### Propuesta concreta para Mistborn (mando Xbox)
- RT: empujar acero (analógico, fuerza 0-1). LT: atraer hierro (analógico). Mantener ambos = natural con gatillos (no es "chord" de botones).
- Pero: LT ya no puede ser "apuntar" → apuntar en LB (mantener/alternar) y lanzar moneda en RB mientras apuntas; o apuntar = L3/clic? (no: GAG desaconseja hold en L3).
- A saltar (mantener = salto alto, sin doble pulsación obligatoria), B agacharse/cancelar, X interactuar/derribar, Y beber frasco (mantener corto).
- RB: contraataque. LB mantener: rueda de metales (stick derecho elige, tiempo ralentizado), toque = alternar último metal.
- L3: correr (toggle por defecto). R3: fijar objetivo; flick del stick derecho mientras fijado = ciclar.
- Cruceta: arriba Foco de travesía (toggle), abajo escuchar (toggle), izq/der metales rápidos.
- Todo remapeable a nivel de acción; opciones Hold/Toggle por verbo; opción velocidad de juego.

---

## 3. Godot 4: reasignación en tiempo de ejecución

### Documentación oficial [V]
- InputMap (https://docs.godotengine.org/en/stable/classes/class_inputmap.html): "Manages all InputEventAction which can be created/modified from the project settings menu or in code with add_action() and action_add_event()." Métodos: action_add_event "Adds an InputEvent to an action."; action_erase_events "Removes all events from an action."; action_set_deadzone "Sets a deadzone value for the action."; load_from_project_settings "Clears all InputEventAction in the InputMap and load it anew from ProjectSettings." (útil para "restaurar por defecto"). La doc NO dice que se guarde: los cambios en tiempo de ejecución son en memoria; hay que persistirlos.
- Mandos (https://docs.godotengine.org/en/stable/tutorials/inputs/controllers_gamepads_joysticks.html): "Godot makes it possible to support both keyboard and controller input without having to write separate code paths."; deadzone: "The default value is `0.5`, but you can adjust it on a per-action basis in the Project Settings' Input Map tab." (0.5 es alto para sticks de cámara/movimiento: bajar). "Since Godot 4.5, the engine relies on [SDL 3] for controller support on Windows, macOS, and Linux." "On Windows Godot only supports up to 4 controllers at a time." "controller inputs can by default be seen by **all** windows".
- Input (https://docs.godotengine.org/en/stable/classes/class_input.html): get_vector "has its length limited to 1 and has a circular deadzone" / "By default, the deadzone is automatically calculated from the average of the action deadzones." get_action_strength "Returns a value between 0 and 1 ... If the action is mapped to a control that has no axis such as the keyboard, the value returned will be 0 or 1." (→ empujar/atraer funcionan igual con tecla y gatillo). ignore_joypad_on_unfocused_application: "joypad input ... will be ignored ... when the application is not focused."
- InputEventJoypadMotion (https://docs.godotengine.org/en/stable/classes/class_inputeventjoypadmotion.html): "One InputEventJoypadMotion represents one axis at a time." axis_value "ranges from -1.0 to 1.0". (Los gatillos son ejes; al reasignar hay que guardar eje + signo.)
- ConfigFile (https://docs.godotengine.org/en/stable/classes/class_configfile.html): "store Variant values on the filesystem using INI-style formatting"; ejemplo `config.save("user://scores.cfg")`.
- FileAccess (https://docs.godotengine.org/en/stable/classes/class_fileaccess.html) get_var: "Deserialized objects can contain code which gets executed." "Do not use this option if the serialized object comes from untrusted sources".

### Demo oficial [V]
https://github.com/godotengine/godot-demo-projects/tree/master/gui/input_mapping — README: "Click the buttons to change the bound keys." "Persists the keys to disk, so they are preserved after the project is restarted."
Código (KeyPersistence.gd, ActionRemapButton.gd, descargados): autoload que guarda `user://keymaps.dat` con `file.store_var(keymaps, true)` / `file.get_var(true)` (objetos completos). Solo guarda el PRIMER evento de cada acción (`action_get_events(action)[0]`) y solo teclado (`_unhandled_key_input`; comentario: "You can use the `_input()` callback instead, especially if you want to work with gamepads."). Remapeo = `InputMap.action_erase_events(action)` + `action_add_event(action, input_event)`.

### Coste/complicación (análisis propio)
- Núcleo pequeño (~100-200 líneas GDScript): captura de evento, erase/add, guardado, restaurar defaults con load_from_project_settings.
- Lo que complica:
  1. Teclado y mando en la misma acción: no usar `erase_events` a ciegas; borrar solo eventos del mismo tipo de dispositivo (InputEventKey/MouseButton vs JoypadButton/JoypadMotion).
  2. Guardar tipos primitivos (keycode/physical_keycode, button_index, axis+signo) en ConfigFile en vez de objetos con get_var(true) (riesgo de ejecución de código si alguien comparte un archivo de config). [M] physical_keycode para que WASD siga en su sitio en AZERTY.
  3. Ejes: al capturar un eje ignorar valores pequeños (umbral) para no asignar ruido del stick.
  4. Conflictos (misma tecla en dos acciones) y teclas reservadas (Esc/menú: XAG pide que también Esc sea remapeable).
  5. Prompts deben leer InputMap en vivo (XAG: etiquetas correctas tras remapear).
  6. Deadzone por acción (action_set_deadzone) + sensibilidad propia de cámara (XAG: ±50 %).

### Steam Input como alternativa [V parcial]
https://partner.steamgames.com/doc/features/steam_controller/getting_started_for_devs
- "The Steam Input API is designed to allow you to easily enable full support for Steam Input devices in your game." "shouldn't take more than a few days of work."
- Sin integrar: "When Steam is sending gamepad input it will appear in your game as regular Xbox controller input." (Godot lo ve como mando XInput normal → funciona gratis en Steam, el jugador remapea desde Steam.)
- Glifos: "When you display an onscreen prompt, don't cache the origins and keep displaying the first results."
- "Gamepad and mouse input should be possible simultaneously."
- Conclusión: Steam Input no sustituye al remapeo en el juego (fuera de Steam no existe; XAG/GAG piden remapeo dentro del juego), pero es red de seguridad gratis. Integración nativa en Godot requiere GDExtension (GodotSteam) [M].

---

## 4. Rueda radial: mando vs ratón
Verificado:
- Dishonored 2: la rueda ralentiza el tiempo (nota de parche oficial, ver §2).
- TLOU2 ofrece "Slow motion ... While Aiming" como opción, no como rueda.
- Ghost of Tsushima: "Aim / Switch Ranged Weapons and Ammo" en el mismo botón (mantener apuntar + selección) [V pie de imagen]; [S] cruceta mientras L2.
Sin verificar [M]: Horizon (mantener L1 → rueda con cámara lenta, stick derecho elige), Spider-Man (mantener L1 → rueda de gadgets con ralentí), AC IV (rueda de armas con pausa), Batman AK (cruceta).
Recomendación:
- Mando: mantener botón abre rueda, stick derecho elige por ángulo (zona muerta ~0.5 para no elegir sin querer), soltar confirma; tiempo ralentizado o pausado (en sigilo, pausar es más accesible: GAG Advanced "actions that can be carried out while paused").
- Ratón: mismo botón, elegir por dirección del movimiento del ratón (no posición absoluta), clic izquierdo o soltar = confirmar; varios metales encendidos: clic sobre segmento = alternar sin cerrar.
- Alternativa digital obligada (XAG: no exigir stick): cruceta/teclas numéricas para alternar cada metal; opción "rueda: mantener/alternar".

---

## 5. Detección del dispositivo activo y prompts en caliente
- Godot [V]: Input.joy_connection_changed "Emitted when a joypad device has been connected or disconnected."; get_joy_name "e.g. `PS4 Controller`"; get_joy_guid "SDL-compatible device GUID".
- Técnica estándar [M, no hay página oficial que lo describa]: en un autoload, `_input(event)`: si event es InputEventKey/InputEventMouseButton/InputEventMouseMotion (con movimiento > umbral) → teclado; si InputEventJoypadButton o InputEventJoypadMotion con |axis_value| > deadzone → mando; emitir señal `device_changed` solo si cambia; los prompts se suscriben y redibujan. Usar get_joy_name para elegir glifos Xbox/PlayStation/Nintendo.
- Steam [V]: no cachear glifos (cita arriba); permitir ratón + mando a la vez.
- XAG 107 [V]: los prompts deben reflejar el remapeo actual → los prompts deben leer InputMap.action_get_events() en vivo, no texto fijo.
- Plugins comunitarios para glifos/prompts existen [M] (p. ej. "Input Prompts", "Controller Icons" en Asset Library) — sin verificar nombres.

---

## Lista de no verificados
- Mapeos concretos de AC IV, Batman AK, Horizon ZD, Dishonored 2 (mando), Spider-Man (rueda/ralentí), Tsushima (botones exactos, ralentí).
- 403: strategywiki.org (Spider-Man, Horizon, Batman), support.insomniac.games, primagames.com.
- 404: playstation.com páginas de accesibilidad de Spider-Man Remastered, Ghost of Tsushima, Horizon ZD Remastered.
- Números/títulos de otros XAG (112, 117).
