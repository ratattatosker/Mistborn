# Matriz de aceptación AC-01 a AC-15

Evidencia = prueba automática que lo comprueba. Núcleo: `packages/control_core/test/` (`dart test`). App: `app/test/` (`flutter test`). Codemagic ejecuta ambas antes de compilar la APK.

Estado: **Cumple** (probado) · **Parcial** (probado en parte; se dice qué falta).

| ID | Criterio | Estado | Evidencia |
|---|---|---|---|
| AC-01 | Crear catálogo, abrir el primer ciclo y cargar inventario inicial | Cumple | `repo_test`: flujo manual completo; `ui_test`: recorrido; `backup_test`: importar conteos |
| AC-02 | Ciclo posterior hereda exactamente el inventario final confirmado | Cumple | `repo_test`: flujo manual completo (abrir, cerrar, heredar, reabrir) |
| AC-03 | Seis turnos; efectivo y Dinero de Venta por turno, día y ciclo | Cumple | `anexo_a_test`: A.1 y A.2 |
| AC-04 | Informe nocturno con turno y acumulados de ambos turnos del día | Cumple | `anexo_a_test`: 10.2 (incluye aviso si falta el matutino) |
| AC-05 | Cambio de precio global en cualquier día; entradas simultáneas o posteriores con el precio nuevo; sin ventas por período | Cumple | `anexo_a_test`: A.3; `price_test`: días 1, 2 y 3, dos cambios en un turno, precio anterior incoherente |
| AC-06 | Inventario final con precio vigente, producto y cantidad | Cumple | `anexo_a_test`: A.6 (finales de A.7, 51 líneas); `export_test`: CSV |
| AC-07 | El cierre reproduce totales y estructura del caso 08–10/12/2026 | Cumple | `anexo_a_test`: A.6, comparación literal del texto, con las decisiones D-04 |
| AC-08 | Importación con fecha de envío distinta de la fecha comercial | Cumple | `interpret_test`: estructura (enviado 10/12, contenido 09/12); `acceptance_test`: mensajes desordenados |
| AC-09 | Pregunta por etiquetas desconocidas, permite editarlas y guarda la regla según ámbito | Cumple | `interpret_test`: alias y conceptos aprendidos, huella de formato y motivo de la regla; `acceptance_test`: prioridad formato > persona > global, conflicto y migración v3 → v4; `ui_test`: dudas en el flujo |
| AC-10 | Reinversión también mostrada como entrada no duplica stock | Cumple | `anexo_a_test`: 6.5; `ui_test`: mensaje de turno (entrada de 105 con reinversión incluida) |
| AC-11 | Acumulado diario no se suma como operación del turno | Cumple | `interpret_test`: nocturno con acumulados; `anexo_a_test`: conciliación |
| AC-12 | Importación incompleta conserva lo desconocido y muestra incidencias | Cumple | `interpret_test`: líneas sin interpretar se conservan; `anexo_a_test`: pendientes conservados; `acceptance_test`: importación fallida no deja restos |
| AC-13 | Corregir la importación actualiza vista previa, importes, saldos e informes antes de confirmar | Cumple | `interpret_test`: AC-13 (corregir gasto y baja cambia Dinero de Venta, saldo teórico e informe). La pantalla recalcula la vista previa con el motor real en cada cambio |
| AC-14 | Ningún error de IA o conexión impide operar offline | Cumple | 100 % offline (D-10): sin IA ni red, SQLite local e intérprete determinista. La APK de release no tiene permiso de Internet. Todas las pruebas corren sin red |
| AC-15 | Backup restaurable en instalación limpia con todos los registros | Cumple | `acceptance_test`: AC-15 (copia de un móvil restaurada en una base nueva; cierre idéntico, trabajador, decimales y equivalencias); `backup_test`: restauración real y copia dañada rechazada |

## Fuera de la matriz
- APK: se compila solo en Codemagic. No se ha probado en un móvil real (compartir, abrir archivos, copias en almacenamiento de Android).
- Solo se importa texto plano (D-09). Sin IA ni red (D-10).
