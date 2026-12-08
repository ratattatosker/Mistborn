# Pass 22 — Feedback del beta tester sobre Pass 20

Build `MISTBORN_004_PASS_022_BETA_FEEDBACK` · versión `0.1.0-pass22` · Godot 4.7.2. Incluye todo Pass 21.

Origen: los mensajes de un beta tester sobre la build de Pass 20 (7 puntos). Antes de tocar nada se comprobó en el código y en el motor qué seguía igual en Pass 21.

## 1. Estado de cada punto antes de este pase

| # | Punto del tester | Estado real en Pass 21 |
|---|---|---|
| 1 | Las siluetas azules, solo con el Estaño | Ya era así: sin Estaño ningún cuerpo tiene silueta. **Pero** solo se pintaba lo que tapaba una pared: alguien a la vista dentro de la bruma no se resaltaba, así que el Estaño parecía «solo despejar la niebla». |
| 2 | Agarrarse a las paredes | No existía (solo subir cornisas, Pass 19). |
| 3 | Peltre automático en aterrizajes duros; volver al refugio a cada rato | No existía. Sin Peltre ardiendo, una caída grande mataba y te mandaba al refugio. |
| 4 | Saltar más alto | Sin cambios: 1,26 m medidos. |
| 5 | Estaño: quitar el avivado; quemarlo ya despeja la bruma y muestra las siluetas | Sin cambios: quemar daba bruma ×0,28; avivar (Ctrl) ×0,07, siluetas a 75 m y deslumbramiento. |
| 6 | Monedas: solo en vertical y caen lentas | Sin cambios: empuje fijo hacia arriba, moneda lanzada a 8 m/s. |
| 7 | Más fuerza, menos flotación, más gravedad, menos daño por caída | Sin cambios: gravedad 9,81, vuelo ×0,58 (5,7 m/s²), fuerza ×1,40. Un Coin Jump sostenido subía hasta ~74 m. |

## 2. Qué cambia

### Física (puntos 4 y 7) — se prioriza la sensación sobre el realismo
| | Pass 21 | Pass 22 |
|---|---|---|
| Gravedad | 9,81 m/s² | **15** m/s² |
| Gravedad en vuelo alomántico | ×0,58 = 5,7 m/s² | ×0,80 = **12** m/s² |
| Salto a pie | 4,9 m/s → 1,26 m | 7,75 m/s → **2,0 m** (con Peltre ~4,2 m, avivado ~6,1 m) |
| Fuerza alomántica (`HERO_STRENGTH`) | 1,40 | **2,60** |
| Aceleración máxima de un metal ligero empujado | 80 m/s² | **200** m/s² |
| Caída sin daño | 13 / 27 / 45 m/s | **19 / 40 / 60** m/s (sin Peltre ≈ 12 m de altura) |
| Daño por m/s de exceso | 9 | **4** |
| Tropiezo al aterrizar | ≥ 9 m/s | ≥ 13 m/s |
| Cornisa alcanzable | 1,6 / 2,6 m | **2,4 / 4,0** m |
| Velocidad máxima | 34 m/s | sin cambios |

La flotación con trípode sigue funcionando: el umbral para formarla sube de 6 a 12 m/s de subida, en proporción al empuje.

### Peltre instintivo (punto 3)
Si aterrizas por encima de la velocidad segura con Peltre en la reserva pero **sin quemarlo**, el cuerpo gasta un golpe de Peltre: 4 + 0,8 por cada m/s por encima de 19. Aterrizas como si ardiera (seguro hasta 40 m/s, daño ×0,7) y **ese aterrizaje no puede matarte**. Si no llega el Peltre, la protección es parcial. Aviso en pantalla: «PELTRE INSTINTIVO · −N». Se desactiva en el inspector (`Player/Vitals → auto_pewter_on_hard_landing`).

La muerte sigue llevando al último refugio. Ahora solo se muere de una caída sin nada de Peltre o por los golpes de los guardias.

### Agarre a paredes (punto 2) — `scripts/metals/wall_grab.gd`
- En el aire, moviéndote contra una pared casi vertical, te agarras. Para seguir agarrado no hace falta mantener ninguna tecla: resbalas a 1 m/s, y a 0,15 m/s con Peltre.
- **Espacio:** saltas hacia arriba y separándote de la pared. Con WASD añades impulso a lo largo de la pared. Espacio otra vez hace el Coin Jump.
- **Z:** te sueltas. Mientras mantengas Z no vuelves a agarrarte.
- **Q/E:** te sueltas y el poder funciona como siempre. Con Q/E mantenido o con un Coin Jump activo no te agarras.
- Si hay una cornisa a tu alcance y empujas hacia ella, la subida de cornisa tiene prioridad.
- No te agarras a menos de 0,8 m del suelo (para que un salto normal contra una pared no te enganche), ni si caes a más de 16 m/s (32 con Peltre).
- Al agarrarte haces un ruido suave de 5 m en el bus de sonido.

### Estaño (puntos 1 y 5)
- **Sin avivado.** Quemarlo (V con Estaño elegido) ya lo hace todo: bruma ×0,07, visión nocturna, gran distancia de dibujado, brillo del metal ×2,9 y siluetas a 75 m.
- **Siluetas:** tras una pared, relleno sólido #008CFF (como antes). **A la vista:** contorno azul y un tinte tenue. Así se distingue a la gente dentro de la bruma.
- Sin Estaño no hay contorno de ningún tipo.
- Ctrl con el Estaño elegido es ahora el Foco (como con Acero/Hierro).
- Desaparecen con el avivado el deslumbramiento, la supresión del dolor y el aplazamiento del agotamiento del Peltre.

### Coin Jump (punto 6)
- **WASD inclina el empuje** hasta 30° desde la vertical, relativo a la cámara. Se lee en cada tick mientras mantienes Espacio, así que puedes ir corrigiendo la trayectoria. La moneda sale hacia el lado contrario (abajo y atrás) y te empuja hacia arriba y hacia donde apuntas. Sin WASD el salto es vertical, como antes.
- La moneda sale a 18 m/s (antes 8) y el empuje la acelera hasta 200 m/s² (antes 80).
- Ajuste: `Player/Steel → coin_jump_max_tilt_degrees` (0 = comportamiento de Pass 21).

## 3. Medidas (Godot 4.7.2, headless, física a 60 Hz)
| | Pass 21 | Pass 22 |
|---|---|---|
| Salto a pie | 1,26 m | 2,06 m |
| Coin Jump desde el suelo: subida 0,7 s después de lanzar la moneda | — | 11,6 m |
| Ídem manteniendo W | — | 10,2 m y 15,8 m/s hacia delante |
| Moneda lanzada con W | (0, −8, 0) m/s | (0, −18,9, +10,6) m/s: abajo y atrás |
| Moneda desde 25 m de altura hasta el suelo | ~0,7 s | 0,42 s |
| Caída desde 90 m sin Peltre en la reserva | — | 45,6 m/s: mueres |
| Ídem con 100 de Peltre en la reserva (sin quemar) | moría | gasta 25 de Peltre y quedas con 84 PV |
| Caída desde 10 m sin Peltre | ~14 m/s → ~9 de daño (calculado) | 17,1 m/s: sin daño |
| Agarre: lo que resbalas en 1 s | — | 1,0 m |
| Salto desde la pared | — | 7,5 m/s arriba y 6,0 m/s hacia fuera |

QA visual (`tests/tin_outline_probe.tscn`, render por software bajo Xvfb): en la Noche de bruma, sin Estaño la plaza se pierde a ~30 m. Con Estaño, la bruma casi desaparece y las personas a 24 m y en el lateral se ven con contorno azul.

## 4. Pruebas
`tests/pass22_feedback_playtest.tscn` (nueva). Se actualizaron estos contratos, que cambian a propósito:
- **Pass 19:** salto de 1,8 a 2,3 m; las caídas sin Peltre se miden con la reserva vacía (30 m y 90 m).
- **Pass 20 sistemas:** el avivado se comprueba con el Peltre; el Estaño tiene dos niveles; bruma ×0,07; siluetas fuera de alcance a 90 m; TIN06 pasa a ser «Ctrl con Estaño = Foco».
- **Pass 20 ciudad:** el Estaño tiene dos estados en la bruma.

## 5. Resultados (Godot 4.7.2, ejecutado)
Player Core 51/51 · Traversal Feel 22/22 · Pass 16–17 12/12 · Pass 18 14/14 · Pass 19 19/19 · Pass 20 sistemas 56/56 · Pass 20 ciudad 14/14 · Pass 21 guardias 22/22 · Pass 21 ciudad 6/6 · Pass 22 feedback 18/18.

## 6. Pendiente o sin probar
- El tacto con teclado y ratón está sin probar. Los números son un primer ajuste y se cambian en el inspector.
- El agarre no tiene animación: el cuerpo sigue en la pose de aire.
- Las fachadas de la ciudad están hechas con colisiones de celda. Puede haber paredes donde el agarre falle por la forma de la colisión.

## 7. Prueba manual (10 minutos)
1. En la plaza, salta: deberías ver ~2 m. Prueba con R (Peltre).
2. Coin Jump (Espacio ×2, manteniendo) sin tocar nada: vertical. Repite manteniendo W: sales hacia delante. Cambia de tecla en el aire para corregir.
3. Desde un tejado alto, déjate caer sin Peltre ardiendo: aparece «PELTRE INSTINTIVO» y no mueres.
4. Salta con Acero contra una fachada y empuja hacia ella: te quedas agarrado. Espacio para saltar, Z para soltarte.
5. Noche de bruma, con el Estaño elegido pulsa V: la bruma casi desaparece y la gente lleva contorno azul (sólido tras las paredes). Ctrl: Foco, no avivado.
