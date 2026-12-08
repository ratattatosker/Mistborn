# Playtest Verification — Pass 13 · Focus Maneuver Assist

## Controles
- `Ctrl` mantener: Allomantic Focus.
- `V` toggle: Allomantic Sight.
- `Q`: Steel.
- `E`: Iron.
- `WASD` + `Space`: movimiento/intención de targeting.
- `F5`: reiniciar en North Skaa.
- `F3`: información de depuración.

## 1. Focus no debe pausar el movimiento
1. Empieza a caminar y mantén Ctrl.
2. Sigue moviéndote con WASD y salta.
3. Comprueba que el personaje y la cámara responden normalmente.
4. La moneda/proyectil registrado debe ralentizarse, pero seguir moviéndose.

**Esperado:** solo los actores dinámicos registrados van a cámara lenta. El jugador nunca se queda clavado.

## 2. Ayuda en caída y salida
1. Salta desde una plataforma y deja que el personaje descienda.
2. Mantén Ctrl durante la caída y corrige dirección con A/D.
3. Suelta Ctrl mientras sigues cayendo.
4. Sigue corrigiendo la dirección y enlaza Q o E con un anclaje cercano.

**Esperado:** la caída se amortigua y el control aéreo se siente más directo; al soltar Ctrl no hay caída brusca de asistencia en un solo frame. No debe aparecer un impulso ascendente ni flotación artificial. La ayuda de salida dura aproximadamente 0.55 s de descenso.

## 3. Preparar un anclaje y ejecutar
1. Durante una caída, mantén Ctrl + Q o Ctrl + E.
2. Usa la cámara y WASD/Space para seleccionar un anclaje que produzca una reacción útil.
3. Mantén Q/E y suelta Ctrl.
4. Repite con Steel e Iron, con W, Space y W+Space.

**Esperado:** no se aplica fuerza durante Focus; al soltar Ctrl, la fuerza comienza en el primer tick usando el objetivo preparado, si sigue siendo válido. No debe sentirse una pausa entre seleccionar y actuar.

## 4. Cambiar de anclaje durante una acción
1. Adquiere un anclaje con Iron y deja que la atracción esté activa.
2. Sin soltar E, vuelve a mantener Ctrl.
3. Comprueba que la fuerza vieja se suspende sin borrar la velocidad que ya llevas.
4. Apunta a otro anclaje y comprueba el nuevo preview.
5. Suelta Ctrl manteniendo E.
6. Repite el mismo proceso con Steel: Q activo → Ctrl → nuevo anclaje → soltar Ctrl.

**Esperado:** tanto Iron como Steel se reanudan hacia el anclaje nuevo, no hacia el anterior. El controlador inactivo del otro poder no debe borrar el objetivo activo. No debe haber retargeting involuntario fuera de Focus.

## 5. Retención del objetivo preparado
1. Mantén Ctrl + Q o Ctrl + E y apunta a un anclaje válido.
2. Mueve ligeramente la cámara hasta que el objetivo salga del centro de la retícula, sin dejar de estar a alcance y con línea de visión.
3. Suelta Ctrl sin seleccionar otro objetivo.

**Esperado:** el anclaje preparado sigue siendo el objetivo de la acción. Si eliges otro anclaje válido, ese nuevo objetivo lo sustituye; si el original sale de rango o pierde línea de visión, se descarta.

## 6. Movimiento mientras se apunta
1. Desde el suelo, mantén `Ctrl + E + W`.
2. Desplázate con WASD mientras cambias la cámara y el objetivo preview.

**Esperado:** mantener E para preparar Iron no bloquea el movimiento del jugador. Apuntar y desplazarse deben poder coexistir.

## 7. Cosas que registrar
- ¿La ayuda en caída reduce las pérdidas de altura sin sentirse como vuelo?
- ¿La ventana de 0.55 s después de soltar Ctrl alcanza para encadenar otro anclaje?
- ¿La respuesta de dirección 1.80× es controlable o demasiado brusca?
- ¿La transición entre Focus, Steel e Iron es continua o hay saltos, bloqueos o cambio de objetivo inesperado?
- Repite desde ascenso, ápice, caída lenta y caída rápida.

No fuerces una ruta ni un tiempo objetivo. Anota dónde se pierde el control, qué tecla seguía presionada y qué target estaba seleccionado.
