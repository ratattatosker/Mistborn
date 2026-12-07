# Pass 18 — Luthadel desde cero, ajustes y rendimiento para portátil

Equipo de referencia: i3-7100U, 16 GB, Intel HD 620. Objetivo: 60 FPS con el 3D a ~720p.

## Qué cambia

### 1. Ajustes, calidad y medición
- **Renderer por defecto: Compatibility (OpenGL 3).** F8 sigue cambiando a Forward+ (reinicia).
- **Esc = pausa y opciones** (se guardan solas en `user://settings.cfg`):
  calidad, resolución dinámica, objetivo 30/60 FPS, VSync, pantalla completa,
  panel de rendimiento, sensibilidad, invertir Y, FOV (50–75°), efectos de velocidad.
- **Calidad (F7 la cambia en juego):**

  | | Bajo | Medio (defecto) | Alto |
  |---|---|---|---|
  | 3D interno | 540p | 720p | 900p |
  | Sombras del sol | no | no | sí, 60 m |
  | Glow | no | sí | sí |
  | Ceniza (partículas) | 160 | 340 | 560 |
  | Luces reales de farola | 2 | 4 | 8 |
  | Detalle / atrezo / masas | 120 / 70 / 650 m | 170 / 95 / 800 m | 230 / 130 / 950 m |

- **Resolución dinámica:** si la media pasa del objetivo un 10 %, el 3D baja un 5 %; sube despacio
  cuando sobra margen y recuerda el techo que provocó una caída (no "bombea").
- **F3 panel:** FPS, media y 1 % bajo de 5 s, peor frame, CPU, física, draw calls, objetos,
  triángulos, VRAM, GPU, calidad y resolución 3D real.
- **F9 benchmark:** 40 s de vuelo fijo sobre la ciudad. Resultado en pantalla, en consola
  (`BENCHMARK_RESULT`) y añadido a `user://benchmark.txt`. Hazlo en Bajo, Medio y Alto y mándame el archivo.
- El filtro de pantalla de Visión/Foco ya no se dibuja cuando no está activo (antes costaba una copia de pantalla por frame).

### 2. Ciudad nueva (`scenes/luthadel.tscn`, escena principal)
~1,2 km² amurallados, generados con semilla fija (`scripts/city/luthadel_district.gd`):
- **Plaza del Mercado** (inicio): obelisco de hierro, braseros, puestos con armazón de hierro, anillo de farolas, placas para el Coin Jump.
- **Bulevar de Kenton** → **Fortaleza Venture** (torre de 74 m, agujas, balcones y portón de hierro). Fortalezas Hasting y Lekal.
- **Barrio noble** (norte): mansiones, remates de hierro, verjas, farolas cada 26 m.
- **Suburbio skaa** (oeste): casas bajas y densas, callejones, faroles de pared, el **Cantón** con campanario.
- **Fundiciones** (este): naves de diente de sierra, chimeneas de 38–58 m con **bandas de hierro cada 9 m** (escaleras de anclajes), grúas, raíles.
- **Canal** con 4 puentes de hierro, bolardos, barcazas, escaleras al agua. **Ciudad vieja** con torre del reloj.
- **Muralla** sur y oeste (26 m) con púas de hierro, torres y puerta con rastrillo. Norte y este: la ciudad sigue como siluetas (sin metal).
- Al entrar en una zona aparece su nombre arriba.
- F5 vuelve a la salida (plaza).
- El distrito de pruebas antiguo sigue en `scenes/traversal_test.tscn`.

### 3. Pintura
- Un único material pictórico (`scripts/city/city_painted.gdshader`): color por vértice, pinceladas por ruido, **ceniza posada** en todo lo que mira hacia arriba, luz en dos tonos con sombra fría.
- **El metal usable tiene brillo frío y reflejo** → se distingue sin pulsar V. El hierro decorativo que no se puede usar no brilla.
- Ventanas encendidas y farolas brillan por emisión (con glow).

### 4. Luz, niebla, ceniza
- Sol más alto y fuerte, ambiente y relleno frío más altos: se lee mejor el volumen.
- Niebla de distancia más suave y menos saturada; niebla baja en calles.
- Pool de luces: solo las N farolas más cercanas tienen luz real (según calidad).

## Cómo está hecho para tu gráfica
- Cada celda del mapa es **una malla con un material** → 70–100 draw calls en las vistas medidas, 15–72 mil triángulos.
- Tres capas por celda con distancia propia: masas (160 m), detalle y atrezo (80 m).
- Edificios: un cuerpo estático por celda. Cada metal usable: su cuerpo pequeño + objetivo.
- **Targeting con burbuja espacial:** la ciudad tiene ~2.270 metales; la selección solo mira los que están a ≤ 60 m (se recalcula cada 0,2 s o al moverte 10 m). CPU por frame: de 25 ms a ~4 ms en este equipo.

## Medido aquí (Godot 4.7.2)
- Generación de la ciudad: ~0,8 s (en tu i3 calcula 2–3 s).
- Pruebas: Player Core 51/51 · Traversal Feel 22/22 · Pass 16–17 12/12 · **Pass 18 14/14** (`tests/pass18_city_playtest.tscn`).
- Cobertura de metal para volar: 86 % de los puntos a 12 m y 83 % a 25 m tienen ≥ 3 metales a 35 m. Huecos buscados: el centro de la plaza y patios de fortalezas.
- **No medido:** FPS reales en la HD 620 (aquí solo hay render por software). Para eso está F9.

## Prueba de 10 minutos
1. Abre: debe salir en la plaza, mirando al obelisco. Esc → mira las opciones.
2. F3: anota FPS en la plaza. F9 en Medio. Luego F7 a Bajo y Alto y F9 otra vez.
3. Vuela el bulevar hasta la Fortaleza Venture empujando farolas.
4. Ve a las Fundiciones y sube una chimenea por sus bandas (Hierro hacia arriba).
5. Cruza el canal por encima de un puente y sigue la muralla por sus púas.
6. Sin V: ¿distingues el metal usable por el brillo frío?
