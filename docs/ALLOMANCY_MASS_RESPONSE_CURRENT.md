# Allomancy Mass Response — Current

La respuesta de masa actual es deliberadamente binaria. No hay reparto proporcional de la fuerza.

## Steel
- Objetivo más ligero que el jugador → el **objetivo** recibe la interacción y se aleja del jugador.
- Objetivo con masa efectiva igual o mayor que el jugador → el **jugador** recibe la interacción y se aleja del objetivo.

## Iron
- Objetivo más ligero que el jugador → el **objetivo** recibe la interacción y se acerca al jugador.
- Objetivo con masa efectiva igual o mayor que el jugador → el **jugador** recibe la interacción y se acerca al objetivo.

## Objetos bloqueados
Si el objetivo queda bloqueado en la dirección de la fuerza por otro cuerpo, la masa efectiva pasa a ser la suma de toda la cadena de bloqueo:

`masa objetivo + masa bloqueador 1 + masa bloqueador 2 + ...`

La cadena se recorre únicamente en la dirección en la que Steel/Iron intenta mover el objetivo. El contacto por sí solo no suma masa. El `StaticBody3D` del mundo/suelo tiene una masa efectiva grande y cierra la cadena cuando realmente bloquea la dirección solicitada.

Para esta versión temporal, una igualdad exacta de masas se resuelve del lado del jugador.

Esto es una solución gameplay-first y no un solver rígido completo ni una ecuación literal del Cosmere.
