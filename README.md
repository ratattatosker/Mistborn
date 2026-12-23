# Control Comercial

App Android de control comercial: inventario físico, turnos, ciclos e informes. Se reconstruye desde cero según la Especificación Maestra v1.1. Decisiones y estado: `docs/DECISIONES.md`.

## Núcleo de dominio
```
cd packages/control_core
dart pub get
dart test        # incluye el Anexo A (ciclo 08–10/12/2026) literal
```
Requisito: Dart SDK ≥ 3.5.

## App Android (`app/`)
Flutter con SQLite local (sin Internet). Abre el ciclo actual con tres apartados: Turnos (efectivo, ventas anotadas con caja esperada y posibles olvidos, entradas, bajas, gastos, reinversiones, cambios de precio y notas), Inventario (tabla por zonas y cuadre del ciclo) y Cierre (informe en tarjetas, copiable tal cual). Histórico, catálogo, estadísticas y copias en el menú lateral. Rediseño: `docs/DECISIONES.md` D-11, D-12 y D-15. También: copias de seguridad con restauración validada, exportación JSON/CSV, importación de inventario por texto y de mensajes de turno (con preguntas, alias aprendidos y deshacer), incidencias y estadísticas.
```
cd app
flutter pub get
flutter test               # repositorio SQLite y recorrido de pantallas
flutter build apk --release
```
Identificador `com.controlcomercial.nueva`: se instala junto a la v0.9.6 (`com.controlcomercial`) sin tocar sus datos. Codemagic ejecuta pruebas y build con `codemagic.yaml`.

## Aceptación
Matriz AC-01 a AC-15 con la prueba que respalda cada criterio: `docs/ACEPTACION.md`.

## Versión anterior
`Control_Comercial_Codemagic_Kit_v2.zip` contiene la v0.9.6, solo como referencia. Ya no se compila.
