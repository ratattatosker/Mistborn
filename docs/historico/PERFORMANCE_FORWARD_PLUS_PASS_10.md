# Performance & Forward+ — Pass 10

## Configuración

- `renderer/rendering_method = forward_plus`.
- Fallback de Godot a OpenGL/Compatibility permitido si no existe un backend RenderingDevice utilizable.
- En Forward+: FSR1 0.82 por defecto; sharpness 0.0; UI a resolución nativa; MSAA 3D desactivado.
- F7: 0.70 / 0.78 / 0.86 / 0.94.
- SSAO, SSIL, SDFGI, glow, volumetric fog y sombras dinámicas desactivados.
- Geometry batching, materiales de paleta compartida, distancia de descarte y Sight cache se conservan de pases anteriores.
- Si el renderer activo no es Forward+, se utiliza escala 3D 1.0 con bilinear, para evitar que una ruta de fallback empeore la nitidez.

## Hardware objetivo

Intel Core i3-7100U, Intel HD Graphics 620 integrada, 16 GB RAM.

La documentación oficial de Godot 4.7 lista Forward+ para gráficas integradas con Vulkan 1.0 completo y cita como ejemplo Intel HD Graphics 510. Esto indica que Forward+ es una posibilidad dentro de esa generación, pero la ruta concreta depende del driver, del sistema operativo y del backend disponible. <https://docs.godotengine.org/en/4.7/about/system_requirements.html>

## Validación disponible

- Godot 4.7.2 editor import/parse: PASS.
- Player Core runtime: 43/43.
- Traversal Feel runtime: 22/22.
- Distrito estático: 15/15.
- Luthadel estático: 16/16.
- Xvfb: no expone `VK_KHR_surface`; Godot cae a Compatibility/OpenGL. El fallback a resolución nativa se activa y elimina la advertencia de FSR no compatible.

No se dispone de la Intel HD 620 física del usuario. No se afirma que el FPS del PC haya subido: debe medirse localmente. La prueba Xvfb confirma la carga del mapa, no el rendimiento de Forward+.
