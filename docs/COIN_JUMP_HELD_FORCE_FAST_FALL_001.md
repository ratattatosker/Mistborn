# Coin Jump — Held Steel + Faster Coin Fall 001

## Entrada y ciclo de vida
- Primera pulsación de Space: salto normal.
- Segunda pulsación dentro de la ventana: crea una moneda e inicia el Steelpush hacia abajo.
- La segunda pulsación debe seguir mantenida para que Steel continúe aplicando fuerza.
- Soltar Space detiene la aplicación de fuerza en el siguiente tick físico, igual que soltar Q.
- Al cancelar la fuerza, la moneda permanece como cuerpo físico y continúa cayendo con la velocidad acumulada. No se le asigna ni se borra la velocidad para simular una reacción.
- Activar Iron o desactivar la alomancia también termina la interacción Coin Steel activa, igual que las condiciones equivalentes detienen el Steelpush normal. Si la alomancia ya está desactivada al hacer Space×2, no se consume ni invoca una moneda.

## Hacer que la moneda llegue antes
Se compararon estas opciones:
1. **Multiplicar la gravedad de la moneda especial**: la opción elegida. Es local a la caída especial, sencilla de revisar y no cambia la fuerza de Steel compartida.
2. Bajar el punto de aparición: menos caída, pero aumenta el riesgo de que la moneda aparezca dentro del personaje o cerca del suelo.
3. Asignar velocidad inicial hacia abajo: todavía más inmediata, pero introduce un lanzamiento artificial que puede hacer que la moneda parezca impulsada por un atajo en vez de por Steel.
4. Aumentar la fuerza de Steel: no se elige porque también cambiaría Steelpush normal e Iron o rompería la regla de compartir potencia.

## Parámetro
- `MistbornCoin.STEEL_SPECIAL_DROP_GRAVITY_SCALE = 3.0` durante la caída especial.
- Contactar con el suelo o cancelar el proyectil restaura `gravity_scale = 1.0`.
- Las monedas normales mantienen gravedad 1.0.
- Las fuerzas alománticas, la masa efectiva, el cálculo de soporte y el radio de 35 m permanecen sin cambios.

## Verificación de regresión
- Mantener Space tras la segunda pulsación aplica fuerza en varios ticks.
- Soltar Space retira la interacción Coin Steel activa sin congelar la moneda ni borrar su velocidad.
- La moneda especial usa gravedad 3.0 durante el descenso y vuelve a 1.0 al tocar el suelo/cancelarse.
- Q continúa deteniendo su Steelpush al soltar Q.
- Requiere validación dentro de Godot 4.7.2; el entorno de empaquetado no tiene ejecutable del motor.
