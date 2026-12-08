> **Vigencia (2026-12-08): HISTÓRICO.** Aunque abajo diga «actual», «current» o «fuente de verdad», este documento ya no describe la build. Lo vigente está en `CURRENT_DOCUMENTATION_INDEX.md`.

> **Nota V0.4:** este documento conserva el historial/diseño previo. Para el comportamiento actual de runtime, la fuente de verdad es `docs/historico/TRAVERSAL_CORE_RESET_V004.md`.

# Mistborn v0.0.3 — Recuperación de sensación de traversal

## Alcance
Esta build recupera respuesta de salto y Steel, hace Coin Jump menos explosivo respecto de Steel y permite reimpulso durante el vuelo con una nueva moneda.

## Coin Jump
- Impulso inicial reducido.
- Aceleración sostenida reducida y prolongada.
- Límite de velocidad de traversal reducido para evitar que Coin Jump supere ampliamente a Steel.
- Una segunda activación durante el aire consume otra moneda y produce un reimpulso inmediato.
- La moneda anterior deja de ser referencia activa y vuelve a ser recuperable.

## Steel
- Mayor respuesta al objetivo.
- Velocidad radial mínima y máxima ligeramente elevadas.
- Pequeño impulso al comenzar una interacción con un anclaje para evitar sensación de arranque perezoso.
- La intención direccional de WASD sigue siendo una restricción dura; el umbral se amplía para conservar más objetivos diagonales sin aceptar objetivos claramente contrarios.

## Salto
- Mayor impulso vertical base.
- Coyote time y jump buffer ligeramente ampliados.
- Mejor control horizontal durante el aire.

