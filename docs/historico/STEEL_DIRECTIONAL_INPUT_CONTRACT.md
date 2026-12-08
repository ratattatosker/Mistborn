> **Vigencia (2026-12-08): HISTÓRICO.** Aunque abajo diga «actual», «current» o «fuente de verdad», este documento ya no describe la build. Lo vigente está en `CURRENT_DOCUMENTATION_INDEX.md`.

> **Nota V0.4:** este documento conserva el historial/diseño previo. Para el comportamiento actual de runtime, la fuente de verdad es `docs/historico/TRAVERSAL_CORE_RESET_V004.md`.

# Steel — Dirección del input como restricción dura

Cuando el jugador mantiene una dirección WASD y usa Steel, la dirección de la trayectoria deseada tiene prioridad absoluta durante la adquisición del objetivo.

- W/A/S/D se convierte a dirección relativa a la cámara.
- Para Steel se calcula la dirección real en la que ese objetivo empujaría al personaje.
- Un objetivo fuera del cono duro de intención no puede ser seleccionado, conservado ni recuperado mientras ese input siga activo.
- La puerta dura usa `allomantic_input_hard_intent_angle_degrees` (60° por defecto). Por eso W no puede elegir un objetivo cuya acción de Steel envíe al personaje hacia A, ni hacia una desviación lateral fuerte.
- Los objetivos que están prácticamente arriba o abajo, sin componente horizontal significativa, siguen siendo válidos: no contradicen la intención W/A/S/D.
- El criterio es una restricción de selección, no una simple bonificación de puntuación.
- Sin WASD activo no se impone esta restricción; el targeting conserva su comportamiento contextual normal.
