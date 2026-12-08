# Mistborn v0.0.1 — Reset del núcleo de traversal

Esta build reemplaza el modelo acumulado de traversal por un núcleo coherente de velocidad, impulso, gravedad y objetivo.

## Principios

- Steel añade aceleración en la dirección opuesta al metal objetivo; no persigue una velocidad radial deseada.
- Iron mantiene el comportamiento contextual de tirón breve o llegada.
- Coin Jump es un impulso discreto y acumulable, no vuelo ni thrust sostenido.
- Un Coin Jump aéreo añade un nuevo impulso sobre el momentum existente.
- Un reimpulso puede superar parte del momentum descendente para que la gravedad no anule la acción cerca del suelo.
- La cota de alcance idéntica a Steel/Iron (32 m en la build actual) se resuelve con energía balística disponible, sin frenazo al alcanzar una altura.
- El salto normal conserva gravedad y coyote/buffer para respuesta consistente.
- El control aéreo permanece suave y conserva momentum cuando no hay input.
- La intención de WASD continúa siendo una restricción dura para la selección direccional de Steel/Iron.

## Recuperación de monedas

Las monedas usadas por Coin Jump continúan existiendo en el mundo. Tras impactar con geometría, recuperan el comportamiento de recogida por contacto. Iron también puede atraerlas hasta el jugador.

## Minimap

El trazado de segmentos se recorta contra el círculo del minimapa para impedir que calles, bloques se dibujen fuera de sus límites.

## Librerías

Las librerías de Luthadel permanecen congeladas y fuera del runtime. No se cargan, importan ni consultan desde código ejecutable.
