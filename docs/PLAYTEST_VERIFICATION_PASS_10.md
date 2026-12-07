# Playtest Verification — Pass 10

## Controles

- WASD: movimiento relativo a la cámara.
- Q: Steel.
- E: Iron.
- Space: salto; también declara intención vertical cuando se adquiere un objetivo alomántico.
- Ctrl mantenido: Allomantic Focus.
- V: Allomantic Sight (toggle).
- F3: depuración/rendimiento.
- F5: reiniciar el recorrido.
- F6: iniciar/detener ensayo CSV.
- F7: cambiar escala 3D cuando Forward+ está activo.

## A. Focus

1. Pulsa y mantén Ctrl. Debe aparecer arriba el panel `ALLOMANTIC FOCUS [CTRL HELD] · WORLD 0.20×`; los bordes de pantalla se vuelven cian.
2. Lanza una moneda o utiliza Coin Jump. Mientras Ctrl siga pulsado, la moneda debe moverse mucho más lentamente.
3. Suelta Ctrl. La moneda debe recuperar gradualmente su escala temporal normal.
4. En caída libre, mantén Ctrl. Comprueba que la caída sea menos agresiva y que el personaje siga respondiendo a WASD.
5. Utiliza Q/E mientras mantienes Ctrl. La dirección de maniobra aérea debe responder mejor sin que aparezca impulso vertical gratuito.
6. Confirma que al soltar Ctrl el HUD desaparece y el movimiento vuelve al perfil normal.

## B. Selección de objetivos por intención

Realiza las pruebas en la zona de inicio, donde hay placas físicas bajo el personaje y andamios elevados.

| Entrada al pulsar Q/E | Resultado esperado |
|---|---|
| W | El objetivo seleccionado produce la mayor reacción natural hacia delante, entre candidatos compatibles. |
| Space | Steel prioriza una placa debajo del personaje; Iron prioriza un anclaje elevado. La reacción real debe apuntar hacia arriba. |
| W + Space | El selector prioriza una reacción diagonal hacia delante y arriba, si existe una. |
| A o D | La reacción favorece el desplazamiento lateral solicitado. |
| Sin objetivo compatible | No se aplica una fuerza en dirección contraria para “salvar” la acción. |

Importante: el objetivo se fija al pulsar Q/E. Cambiar la entrada mientras se mantiene la tecla no debe cambiar el objetivo. Suelta y vuelve a pulsar para adquirir otro.

## C. Sensación de caída y ápice

1. Salta sin poderes y registra la sensación de ápice.
2. Repite con W+Space+Q y luego W+Space+E.
3. Compara el tiempo entre ápice y la siguiente aceleración visible.
4. Suelta y vuelve a pulsar el poder: comprueba que el nuevo objetivo se adquiere inmediatamente y que no existe una animación/cooldown bloqueante.
5. Mantén Focus en una repetición y compara el control aéreo y la caída.

No esperamos vuelo automático ni hover. Sí esperamos que los objetivos del mapa permitan crear fuerzas útiles para seguir en el aire.

## D. Sight y mapa

1. Pulsa V: deben aparecer hasta 12 líneas metálicas visibles.
2. Mira las placas del suelo y los anclajes elevados.
3. Comprueba que Sight y el retículo siguen legibles a escala 3D 0.82.
4. Si los FPS son insuficientes, usa F7 para probar 0.78 o 0.70; si hay margen, 0.86 o 0.94.

## E. Forward+ y rendimiento

1. Ejecuta el proyecto en el PC del usuario y comprueba que F3 identifica el renderer real.
2. Si Forward+ inicia correctamente, la imagen debe usar FSR1 y el perfil 0.82.
3. Si aparece `RENDERER_FALLBACK`, Godot cayó a Compatibility y el proyecto debe usar resolución 3D nativa para evitar blur. No interpretar esa ejecución como Forward+.
4. Anota FPS estables, resolución del escritorio, renderer activo y escala FSR.

## Datos que conviene devolver

- Renderer activo (Forward+ o Compatibility).
- FPS con Sight apagado/encendido.
- FPS con Focus apagado/encendido.
- ¿W/Space/W+Space seleccionan anclajes útiles?
- ¿Cuánto mejora el control al mantener Focus?
- ¿El ápice sigue sintiéndose muerto?
- ¿La imagen a 0.82 es suficientemente nítida?
- ¿El mapa ofrece suficiente cantidad y distribución de líneas?
