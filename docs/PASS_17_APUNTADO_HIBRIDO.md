# Pass 17 — Apuntado híbrido por poder

Construido sobre Pass 16. **No se ha ejecutado Godot al preparar esta pasada.**

## Idea

Cada poder elige su metal con la regla que tiene sentido físico:

- **Acero (Q) — por intención.** Empujar te aleja del metal, así que el metal útil suele estar
  detrás o debajo de ti. Acero elige el metal cuya fuerza te lleva **hacia donde miras**
  (WASD inclina esa dirección: A/D hacia los lados, S hacia atrás, conservando la inclinación de
  la cámara). Puede estar detrás o fuera de pantalla.
- **Hierro (E) — por retícula.** Tirar te acerca al metal: lo que miras es justo lo que quieres.

## Reglas de Acero, en orden

1. **Bloqueo** (botón central): si hay un metal bloqueado, se usa.
2. **Lanzar**: si apuntas justo a un metal que saldría despedido (más ligero que tú y sin apoyo),
   gana ese. Así Acero sigue sirviendo para lanzar objetos (combate futuro).
3. **Intención**: entre los metales que pueden moverte (anclajes, monedas en el suelo), el de mayor
   utilidad = alineación² × fuerza a esa distancia × pequeño extra por tamaño. Se ignora lo que
   empuja a más de ~60° de tu intención.
4. **Estabilidad**: el elegido solo cambia si otro es un 25 % mejor (no parpadea al mover la cámara).
5. **Bajo los pies**: en el aire, si nada encaja, el metal de debajo (como en Pass 16).

Solo los 6 mejores candidatos pagan rayos de visión y la comprobación de masa: el resto es aritmética.

## Ejemplos (calculados con la fórmula)

| Mirando | Gana |
|---|---|
| Al frente | El anclaje justo detrás, a tu altura |
| 30° hacia arriba | La farola de detrás y abajo (te lanza adelante y arriba) |
| Cualquier dirección | Nunca un metal delante de ti (te frenaría) |

Consejo de juego: para ganar altura con Acero, mira un poco hacia arriba.

## Qué se ve

- Un marcador por tecla: **Q** (lo que empujará Acero) y **E** (lo que atraerá Hierro). Si coinciden, `Q · E`.
- Si el metal de Acero está detrás o fuera de pantalla: **flecha en el borde** apuntando hacia él.
- En el aire o a más de 6 m/s, una **línea tenue** desde el pecho hasta ese metal fuera de pantalla.

## Haz de líneas (Acero en el aire)

Si no es una situación de trípode, al mantener Q Acero añade hasta 2 metales que empujan en casi
la misma dirección (≤ 25°). La fuerza se reparte, así que no es más fuerte: la trayectoria sale
más recta y el empuje dura más, porque si una línea sale de alcance las otras siguen.

## Ajustes

| Qué | Dónde |
|---|---|
| Modo (F2 alterna HÍBRIDO → RETÍCULA → DIRECCIÓN) | `Targeting › aim_mode` |
| Política de cada poder | `steel_aim_policy`, `iron_aim_policy` |
| Ángulo máximo / estabilidad / coste | `Targeting › Intent Aim (Pass 17)` |
| Línea tenue fuera de pantalla | `intent_offscreen_preview_line` |
| Haz de líneas | `Steel › bundle_*` |

Código: `scripts/allomancy/allomantic_aim_model.gd` (matemáticas puras, reutilizable por otros metales: Bronce,
Zinc o Latón podrán elegir personas con la misma utilidad cambiando la dirección de reacción).

## Cambio de comportamiento a vigilar

En el suelo, Q ya no empuja lo que miras: empuja lo que te lleva hacia donde miras (o lo que apuntas
con precisión si es ligero). Si en el suelo prefieres el comportamiento antiguo, F2 → RETÍCULA.

## Prueba (10 minutos, encima de la de Pass 16)

1. En el aire mirando al frente, sin metal delante: Q debe mostrar flecha/línea hacia atrás y lanzarte adelante.
2. Mira 30° arriba: Q debe preferir metal de detrás-abajo y lanzarte adelante y arriba.
3. Con A o D mantenido: el marcador Q cambia a un metal que te empuja hacia ese lado.
4. Gira la cámara despacio: el marcador Q no debe saltar entre metales parecidos.
5. Apunta justo a una moneda suelta delante y pulsa Q: la moneda sale despedida.
6. E mira lo que apuntas, como en Pass 16. Q + E: marcadores distintos, nunca el mismo metal.
7. Ctrl (Foco) en el aire: Q prepara el metal de la flecha aunque esté detrás.
8. Anota cada vez que Q eligió algo que no querías y hacia dónde mirabas.
