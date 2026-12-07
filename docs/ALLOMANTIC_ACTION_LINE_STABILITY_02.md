# Allomantic Action Lines — Stability 02

## Estado
CURRENT — 2026-10-05

## Objetivo
Eliminar por completo el nerviosismo, parpadeo y twist de las líneas activas de Steel/Iron/Coin.

## Reglas vigentes
- La línea activa es un tubo cilíndrico rígido entre el socket del jugador y el punto exacto del metal.
- No usa orientación basada en cámara.
- No usa UV dependientes de distancia para grosor.
- No usa `TIME`, ruido procedural, pulsos, travel noise, breakup ni transparencia animada.
- El extremo del jugador y el extremo del objetivo pueden moverse porque pertenecen al mundo real; el segmento entre ellos no tiene animación propia.
- El material es estable y sin sombras.
- Las líneas de Allomantic Sight usan también un shader estático sin animación temporal, para evitar parpadeos.

## Intención perceptual
La línea debe leerse como una relación física/canónica estable entre el Mistborn y el metal. La energía se comunica por color y emisión, no por vibración o ruido.

## Nota
`ALLOMANTIC_ACTION_LINE_STABILIZATION_01` queda supersedido por este pass.
