# Control Comercial — decisiones de arquitectura (fase 0)

Fuente de requisitos: *Especificación Maestra v1.1* (12/12/2026).

## D-01 · Reconstrucción desde cero, no evolución de la v0.9.6
La v0.9.6 (zip `Control_Comercial_Codemagic_Kit_v2.zip`) queda como referencia histórica, sin borrar.
Motivos:
- Calcula «ingresos estimados por período de precio» (precio × unidades supuestas), algo que la spec prohíbe (2.4, 9.2).
- No tiene importador, staging ni intérprete semántico (secciones 11–13).
- `app_repository.dart` concentra ~3 000 líneas: mezcla datos y reglas. La spec exige un núcleo separado (15.3).
Se reaprovechan ideas, no código: decimal exacto, copias validadas y cadena de ciclos.

## D-02 · Capas
- `packages/control_core`: Dart puro, sin Flutter ni E/S. Contiene decimal, modelo, motor, conciliación e informes. Se prueba con `dart test`.
- App Flutter (fase 2): UI y casos de uso, con SQLite y migraciones. Consume solo `control_core`.
- Importación y semántica (fases 5–6): módulo propio, con staging antes de escribir.

## D-03 · Reglas implementadas en el núcleo
- Dinero de Venta del turno = efectivo + gastos + reinversiones (8.2). Sin efectivo, la cifra queda pendiente; no se pone cero.
- Día = suma de sus dos turnos. Si falta uno: «acumulado diario incompleto».
- Una reinversión con `coveredByEntryId` ya está contada en esa entrada. Sin vínculo, la reinversión es la entrada física (6.4).
- Cambio de precio global. Ante un empate de instante, el cambio va antes que la entrada. El precio final es el último vigente.
- Saldo teórico = último conteo + entradas efectivas − bajas. La diferencia con el conteo físico se presenta como «no explicada»; nunca como venta.
- Las cifras declaradas (TV, acumulados) solo concilian. Nunca se suman.
- Los datos sin semántica (`RawField`) se conservan y generan una incidencia.

## D-04 · Decisiones del director (16/12/2026)
1. Los nombres no cambian con la cantidad: «1 Cigarro Criollo de Caja», «26 Cigarro Criollo de Caja». Se usa el nombre del catálogo, sin singular ni plural.
2. Los dos productos «Raspadura» se mantienen. Cada línea muestra su precio y así se distinguen. Las 50 del 10/12 son las de $120.
3. «0,80» (09/12) = todo el Criollo que había en ese instante (conteo físico total, `SnapshotMeaning.confirmed`). Pasa entero a $800. Las 26 cajas que entraron después ya entran a $800. Esto cumple la regla global de la spec (9.2).
4. «1 942»: sin significado conocido. Se conserva como pendiente de clasificar.
5. «S: 1 400,5» = Salario 1 400,5. Se guarda como nota clasificada y no entra en ningún cálculo: el TV del turno ($28 010) cuadra sin él.
6. El orden de las entradas en el cierre da igual, con tal de que aparezcan todas.
7. Cabecera del cierre: `dd-dd/mm/aaaa` si el ciclo cae en un solo mes; si no, fechas completas.
8. CAMBIOS DE PRECIOS en el cierre: solo «- Producto: de $X a $Y.», sin línea explicativa.
9. FINALES: `precio - producto - cantidad`, precio sin separador de miles, como en A.7.

## D-05 · Fase 2: datos y pantallas
- SQLite (`sqflite`) con SQL a mano y migraciones numeradas (`app/lib/data/db.dart`). Sin generador de código.
- Un libro único de movimientos de producto (entrada, baja, reinversión, precio). El id da el orden del evento.
- Ciclo nuevo: exige el anterior cerrado y hereda su conteo final como inicial.
- Cerrar exige efectivo (o «sin actividad») en los 6 turnos y conteo final de los productos activos. Si hay avisos de conciliación, se confirma antes de cerrar.
- Cada cierre guarda una revisión del informe; reabrir pide motivo y no borra revisiones. No se reabre un ciclo del que ya partió otro.
- Reinversión: si el turno ya tiene una entrada del mismo producto, la app pregunta si está incluida (6.4).
- Conteo vacío = desconocido, nunca cero. En el inventario final se ve el saldo teórico y la diferencia no explicada.
- El precio solo se cambia desde un turno, para que quede en el historial.

## D-06 · Copias, exportación, importación de inventario y estadísticas
- Copias completas en la carpeta privada de la app (`copias/`). La copia manual nunca se borra sola; se guardan las 20 automáticas más recientes.
- Copia automática antes de cerrar, reabrir, importar y restaurar.
- Restaurar: valida integridad, versión, tablas y claves foráneas. Guarda antes la base activa y pide confirmación explícita. Las copias dañadas se listan aparte y no se restauran.
- Para sacar copias o exportaciones del móvil se usa el menú de compartir de Android (`share_plus`).
- JSON del ciclo con versión de formato, fecha, ids y decimales canónicos; CSV del inventario final con `;` y coma decimal.
- Importar inventario: se pega texto «precio - producto - cantidad» (mismo formato que FINALES). Vista previa antes de guardar y una sola transacción.
  - Coincide con un producto solo si el nombre y el precio son iguales.
  - Si el nombre coincide pero el precio no, se avisa («¿producto distinto o cambio de precio?») y la línea queda desmarcada.
  - Las líneas ilegibles se muestran y no se importan.
- Incidencias del ciclo visibles (conciliación financiera y de precios), con evidencia, causa y solución.
- Estadísticas por ciclo: dinero por día, gastos por concepto, reinversiones, bajas valoradas al precio de su momento, diferencias no explicadas y cambios de precio. Sin ventas ni beneficio.

## D-07 · Importación de mensajes de turno (fases 5–7, primera versión)
- Intérprete determinista en `control_core` (`interpret.dart`), sin IA ni Internet. Versión guardada con cada importación.
- Entiende texto pegado y chats exportados de WhatsApp: remitente y fecha de envío se guardan, pero manda la fecha comercial del texto.
- Reconoce encabezado (fecha y turno), secciones (entradas, bajas, gastos, reinversión, cambio de precio) con varios elementos por línea, y etiquetas con importe.
- Expresiones conocidas sin aprender: efectivo, Dinero de Venta del turno o del día, dinero recogido del día. «Dinero de Venta» o «Dinero recogido» sin alcance → pregunta.
- Producto: solo se asigna solo con nombre exacto o alias confirmado. Si no, propone candidatos (palabras, prefijos, una errata; el precio entre paréntesis ordena) y pregunta.
- Reinversión con entrada del mismo producto en el mensaje → pregunta si está incluida (6.4). Sin entrada, la reinversión es la entrada.
- Etiqueta desconocida («TV», «S») o línea ilegible: se conserva tal cual. Si no se clasifica, se guarda como dato sin clasificar; no bloquea.
- Contra el turno destino: lo ya registrado se marca como duplicado y se excluye; un efectivo distinto es un conflicto que bloquea hasta decidir.
- Las respuestas se aplican a todas las líneas con el mismo texto del mensaje. Con «Recordar», se guardan como equivalencia global, que se puede ver y borrar (Catálogo → Equivalencias).
- Vista previa con el motor real (informe del turno e incidencias) antes de guardar.
- Confirmación en una transacción con copia automática previa. Cada dato apunta a su lote (texto original, huella, remitente, recepción) y a su línea de origen.
- Las cifras declaradas (TV, acumulados) se guardan solo para conciliar.
- El mismo texto importado dos veces se detecta y pide confirmación. Una importación se deshace entera (borra lo creado y devuelve efectivo y trabajador).
- Los cambios de precio de un mensaje se aplican antes que sus entradas (coherente con D-04.3).
- No hecho entonces: ámbito por formato (hecho en D-09). XLSX, PDF y OCR, descartados en D-09.

## D-08 · Equivalencias por persona, archivos y aceptación
- Al recordar una respuesta se elige el ámbito: «Solo <remitente>» o «Para todos». Por defecto, solo el remitente si se conoce.
- La equivalencia de una persona prevalece sobre la global para los mensajes de esa persona; no afecta a nadie más.
- Migración v3: las equivalencias anteriores pasan a ser globales, sin perder ninguna.
- Restaurar desde un archivo de fuera de la app: se copia a `copias/`, se valida como cualquier copia y, si no es válida, se borra y se avisa. La restauración sigue pidiendo confirmación y guarda antes la base activa.
- Los importadores abren archivos TXT o CSV (máximo 2 MB, UTF-8). El inventario acepta también el CSV que exporta la propia app.
- Matriz de aceptación con evidencias en `docs/ACEPTACION.md`.

## D-09 · Solo texto plano; ámbito por formato
- Decisión del director: solo se importa texto plano (pegado, chat de WhatsApp, TXT o CSV). Quedan fuera XLSX, PDF y OCR de imágenes.
- Formato de un mensaje = sus etiquetas con importe fuera de secciones, ordenadas (p. ej. «efectivo · tv»). Se calcula sin aplicar equivalencias, así que aprender no lo cambia. Con menos de dos etiquetas no hay formato reconocible y ese ámbito no se ofrece.
- Ámbitos al recordar: no recordar (solo esta importación), solo el remitente, este formato o para todos.
- Prioridad cuando hay varias reglas para el mismo texto: formato, luego persona, luego global.
- Si ya hay una regla distinta para ese texto en el mismo ámbito, la app pregunta si se sustituye.
- Cada dato interpretado dice qué regla se aplicó y de dónde sale («Equivalencia aprendida (de Ana): «TV»»). Versión del intérprete: 2.

## D-10 · 100 % offline
- Decisión del director: la app funciona 100 % sin conexión. No hay IA externa ni ningún servicio en red; la fase 8 queda descartada.
- La interpretación de mensajes la hace solo el intérprete determinista con las reglas confirmadas.
- La APK de release quita el permiso de Internet (`app/android/app/src/release/AndroidManifest.xml`), aunque una librería lo pida. Las variantes debug y profile lo mantienen solo porque Flutter lo necesita para desarrollar.
- Las copias y exportaciones salen del móvil solo cuando el usuario las comparte con el menú de Android.

## D-11 · Rediseño tras la primera prueba en el móvil (21/12/2026)
Decisiones del director. Algunas sustituyen reglas de la especificación (marcadas).
- **Navegación:** la app abre directamente el ciclo más reciente. La barra inferior tiene tres apartados: **Turnos**, **Inventario** y **Cierre**, todos con la misma identidad visual. Histórico, Catálogo, Estadísticas, Importaciones, Equivalencias y Copias están en tarjetas del menú lateral. La lista de ciclos se llama **Histórico**.
- **Estilo:** claro y sobrio. Fondo gris muy claro, tarjetas blancas, cifras grandes con números tabulares y un solo acento azul. Verde = sobra; rojo = falta.
- **Ventas anotadas** (sustituye la prohibición de 2.4): se anotan en el turno con una cuadrícula de productos. Los más anotados aparecen primero. Un toque suma la unidad de venta del producto (1 por defecto; Criollo 0,05 = un cigarro, precio proporcional). Mantener pulsado deja escribir cualquier cantidad (0 la borra). Cada venta usa el precio vigente en su instante.
- **Caja esperada del turno** = ventas anotadas − gastos − reinversiones. Diferencia = efectivo − caja esperada. Solo existe si el turno tiene ventas anotadas.
- **Posibles ventas olvidadas:** si sobra dinero, se listan hasta 5 combinaciones exactas de hasta tres productos, incluidas fracciones de un mismo producto (0,15 Criollo), y se anotan con un toque. Orden: menos productos, menos unidades, más vendidos. Si falta dinero, solo se avisa.
- **Cuadre por inventario** (solo del ciclo; el inventario completo se cuenta al cerrar). Por producto: salió = inicial + entradas − bajas − final. Ese dato se valora a su precio. Si un cambio de precio trae el conteo de ese momento, cada parte se cobra a su precio; si no, se valora al precio nuevo y se marca como estimado.
  - Dinero esperado = suma de esos valores. Diferencia = Dinero de Venta − esperado. Los turnos sin efectivo se avisan.
  - «Salió sin anotar» = salió − ventas anotadas, por producto.
- **Inventario por zonas:** tabla con Producto · Estante · Exhibición · Venta · Frío · Total, donde el total es la suma. Se escribe celda a celda, en cualquier orden, y se guarda al escribir. Vacío = 0 (sustituye a D-05: un conteo empezado pone a 0 lo no escrito).
- **Inventario inicial enlazado:** el inicial de un ciclo ES el final del anterior, no una copia. Corregir uno corrige el otro y su informe. Si se borra el ciclo anterior, el siguiente se queda con una copia propia.
- **Todo se puede** (sustituye D-05):
  - cerrar con datos faltantes, con aviso;
  - editar un ciclo cerrado sin reabrirlo;
  - reabrir sin motivo obligatorio;
  - borrar ciclos, productos (con sus movimientos, ventas, conteos y equivalencias), cualquier dato de un turno e importaciones. Copia automática antes de borrar ciclos o productos.
  - Abrir un ciclo sigue exigiendo el anterior cerrado. Al cerrar no se abre el siguiente.
- **Corregir precio desde el Catálogo:** cambia el tramo vigente desde que empezó (el último cambio de precio o, si no hay, el precio inicial) y todo se recalcula. Un precio nuevo desde hoy sigue siendo un «Cambio de precio» en el turno.
- **Importar catálogo:** «precio - producto» o «precio - producto - cantidad». Desde el Catálogo solo crea productos. Desde Inventario fija el conteo inicial o final.
- **Informes:** se muestran en tarjetas. «Copiar informe» copia el texto con el formato de siempre, sin cambios. El nocturno ya incluye efectivo y Dinero de Venta del turno, y Dinero recogido y Dinero de Venta del día.
- **Firma:** la APK se firma con una clave propia de la app. Codemagic la toma de las variables `CM_KEYSTORE_*`; en local, de `android/key.properties`. La clave no va al repositorio, que es público.
- **Datos:** migración v5 (ventas, unidad de venta, zonas). Los datos de la v0.2 eran pruebas.

## D-12 — Identidad visual oscura y turno de un vistazo (21/12/2026)
El director juzgó fea la v0.3: todo se veía igual y los colores estaban apagados. Decisiones de la ronda de diseño visual:
- **Tema:** oscuro por defecto. En el menú, «Apariencia» permite elegir fondo (Oscuro, Negro o Claro), color de acento (10 colores), tamaño de letra (Pequeña, Normal o Grande) y temas con nombre (Noche, Océano, Esmeralda, Lavanda, Atardecer, Día, Papel). Se guarda en la tabla `settings` (migración v6).
- **Turnos:** el selector de los 6 turnos se mantiene (3 días × Mañana y Noche). Debajo hay dos pestañas:
  - **Turno:** un cuadro grande con el informe en vivo (efectivo, diferencia, caja esperada, Dinero de Venta, gastos, reinversiones, acumulado del día y los movimientos). Tocar una línea abre «Editar» o «Borrar». Un botón copia el informe del turno con el texto exacto. Debajo, cinco tarjetas de colores: Entradas, Bajas y Gastos arriba; Reinversión y Cambio de precio, más grandes, abajo. Tocar una tarjeta añade directamente, con el menor número de toques.
  - **Ventas:** pensada para ir rápido. Una barra fija muestra lo esperado, el efectivo y la diferencia; tocar la diferencia abre las posibles ventas sin anotar. Los productos son botones grandes de color, tres por fila, con icono y la cantidad vendida en grande. Un toque suma una unidad de venta; mantener pulsado permite escribir la cantidad.
- **Iconos de producto:** se eligen por palabras del nombre (pizza, yogurt, cigarro, galleta, refresco...). Si ninguna coincide, se muestra la inicial en un cuadro de color estable para ese producto.
- **Gráficos:** medidor de cuadre (sobra a la derecha en verde, falta a la izquierda en rojo), top productos con barras y, en Cierre, el Dinero de Venta por día con mañana y noche apiladas.
- **Sugerencias de olvidos:** se descartan las combinaciones que piden más unidades de las que hubo (inventario inicial más entradas).
- **Precarga:** en una instalación limpia, la APK crea el catálogo y el inventario inicial reales del director (41 productos con existencias, ciclo desde el día de instalación). Los precios salen del ciclo del 08–10/12, más los que dio el director: Caramelo duros de 30 a $30, Galletas Porleo a $250, Paniquiques Peque a $80 y Raspadura a $120. Los cigarros se venden de 0,05 en 0,05. La precarga ocurre una sola vez.

## D-13 — Fórmula del informe del turno y reinversiones como entradas (21/12/2026)
- **Informe del turno:** «Copiar» da exactamente la fórmula del director. Los bloques van separados por una línea en blanco y solo aparecen si tienen datos, salvo el primero y el de cifras:
  ```
  Entradas 21/12/26 Matutino Isabel
  99 pizzas
  42 pastel de Guayaba (200)

  Gastos
  1980 Prehorneo (Andrés)

  Bajas
  3 pizzas
  1 yogurt

  Reinversión
  5460 en 42 pastel de Guayaba (200)

  Efectivo: 43 930
  Dinero de Venta: 51 370
  ```
  Las cifras van sin «$», y con separador de miles solo desde 10 000. Si hay cambios de precio, se añade el bloque «Cambio de precio» con «Producto: antes a después». El nocturno añade «Dinero recogido del día» y «Dinero de Venta del día» cuando el día está completo (petición anterior del director). Las notas y los datos sin clasificar van al final, solo si existen.
- **Reinversión = entrada:** la mercancía reinvertida que no está incluida en otra entrada figura también en Entradas, en el informe y en la lista del turno. Esa línea se edita o se borra como la reinversión, porque es el mismo dato.
- **Intérprete:** entiende la fórmula del informe al importarla:
  - «Entradas 21/12/26 Matutino Isabel» abre Entradas y toma el trabajador;
  - las reinversiones con el dinero primero («5500 en 50 pasticas»);
  - los gastos con el importe primero («1980 Prehorneo (Andrés)»).
  Antes, esas líneas quedaban sin clasificar y el Dinero de Venta no las sumaba.
- **Sin avisos de «falta»:** si el día está incompleto, el acumulado del día se muestra como «—».

## D-14 — El inventario se guarda celda a celda (23/12/2026)
El director avisó de que el inventario final «a veces no se guarda y a veces sí». Eran tres fallos:
- Al buscar o desplazar la tabla, la fila volvía a crearse con datos anteriores a lo escrito: se veía vacía aunque el conteo estaba guardado.
- Si en esa fila se escribía otra zona, se guardaban las cuatro zonas a la vez y las que se veían vacías quedaban en 0. Ese dato se perdía.
- Un número sin cero delante («,15») o con la coma al final («12,») se guardaba como 0 sin avisar.

Reglas desde ahora:
- Cada celda se guarda sola y al momento, sin espera, y nunca toca las otras zonas.
- La tabla muestra siempre lo que hay en la base. La columna Total solo cambia cuando el dato ya está guardado; si el guardado falla, sale el error.
- «,15» y «.15» son 0,15; «12,» es 12; «0.150» es 0,15 y no 150. La celda no admite un segundo separador.
- Un 0 escrito se queda escrito. Una celda vacía cuenta como 0. Si se vacían todas las celdas de un producto, se borra su conteo.
- Ventas: los toques seguidos sobre un producto se suman todos, aunque el teléfono vaya lento.
- Migración v7: las zonas que no se escribieron pasan de 0 a vacías. Los totales no cambian.

## D-15 — Colores, cuenta escrita y distribución del turno (23/12/2026)
El director rechazó los colores de la v0.4 («ese azul raro me mata») y dijo que la app no era intuitiva: «está mal distribuido», «es una pantalla pequeña», «tampoco quiero mucha navegación» y «los botones de añadir movimientos deben ser pulsables a la primera». Eligió entre cuatro propuestas dibujadas con sus propias pantallas. Esta decisión sustituye el tema de D-12.
- **Tema por defecto, Carbón:** negro neutro. Lo elegido y lo vendido se ponen en blanco. El color se reserva para lo que significa algo: entradas en verde, bajas en rojo, gastos en amarillo, reinversión en violeta, cambio de precio en rosa, y sobra o falta en verde o rojo.
- **Otros temas en Apariencia:** Recibo, Bloques, Café, Día (claro) y Papel (claro). Cada uno trae su fondo, así que ya no hay un ajuste de fondo aparte. El color principal es el del tema o uno de diez. Lo que hubiera guardado de antes pasa a Carbón y conserva el tamaño de letra.
- **La cuenta escrita como a mano:** Efectivo + Gastos + Reinversión = Dinero de Venta, una línea por sumando.
- **Totales del día:** una tabla con Mañana, Noche y Total. Recogido = Efectivo Matutino + Efectivo Nocturno. Venta = Dinero de Venta Matutino + Dinero de Venta Nocturno. La tabla aparece cuando uno de los dos turnos tiene efectivo; un total incompleto se muestra como «—».
- **Tarjetas de movimiento fijas:** las cinco están siempre a la vista al pie del turno, fuera de la parte que se desplaza. Ningún aviso las tapa: «Copiar» confirma en el propio botón. Una prueba las toca una a una en una pantalla de 360×640 con la letra Grande.
- **Elegir producto:** la lista sale con los más usados primero y sin abrir el teclado; se busca solo si hace falta.
- **Ventas:** arriba, «Debería haber», «Hay en caja» y «Sobra» o «Falta». Cada producto vendido tiene un botón «−» que quita una unidad.
- **Trabajador:** se cambia tocando su nombre en el cuadro del turno.
- **Importes:** los decimales solo se ven cuando no son cero, y el signo va delante («-$2 180»).
- **Informe final copiado:** conserva su fórmula. Donde falta un dato dice «pendiente», sin explicar qué falta (petición del director del 21/12).
- **Letra e iconos:** Barlow (licencia OFL) y Lucide (licencia ISC), incluidos en la app para que funcione sin Internet. Los textos de las dos licencias van dentro de la APK.
- **Icono y arranque:** el icono es la cuenta del turno (tres sumandos y el total) sobre negro, en lugar del azul de Flutter. La pantalla de arranque también es oscura.

## Estado por fase (sección 19)
| Fase | Estado |
|---|---|
| 0 Diseño | Este documento |
| 1 Núcleo de datos | Hecho: SQLite con migraciones, claves foráneas y pruebas de repositorio |
| 2 Operación manual (UI) | Hecho: flujo manual completo y persistente; APK por Codemagic |
| 3 Motor de cálculo | Hecho y probado |
| 4 Informes | Cierre y turno hechos; el Anexo A cuadra con las decisiones de D-04 |
| 5 Importador | Hecho, solo texto plano (D-09): mensajes de turno (texto, WhatsApp o TXT) e inventario (texto, TXT o CSV) |
| 6 Semántica | Hecho: alias y conceptos con ámbito global, por persona o por formato; conflictos y motivo de cada regla |
| 7 Conciliación | Cifras declaradas, duplicados, conflictos e incidencias |
| 8 OCR/IA | Descartada: solo texto plano (D-09) y 100 % offline (D-10) |
| 9 Estadísticas y acabado | Parcial: copias, exportación y estadísticas básicas |

## Riesgos
- La APK se compila en local y en Codemagic. Las pruebas de interfaz corren en el ordenador; en el móvil solo la prueba el director.
- Firma: sin la clave propia (`android/key.properties` o `CM_KEYSTORE_*` en Codemagic), `release` usa la firma de depuración y no se instala encima de una APK firmada con la clave propia.
