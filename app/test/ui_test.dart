import 'package:control_comercial/data/db.dart';
import 'package:control_comercial/data/repo.dart';
import 'package:control_comercial/main.dart';
import 'package:control_comercial/ui/import_screen.dart';
import 'package:control_comercial/ui/message_import_screen.dart';
import 'package:control_comercial/ui/stats_screen.dart';
import 'package:control_core/control_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Dec d(String s) => Dec.parse(s);

/// Deja que terminen las consultas a SQLite (E/S real) y repinta.
Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 5; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await t.pumpAndSettle();
  }
}

void main() {
  sqfliteFfiInit();

  testWidgets('recorrido: turno con efectivo y ventas, inventario por zonas y cierre', (t) async {
    t.view.physicalSize = const Size(1080, 6000);
    t.view.devicePixelRatio = 2.5;
    addTearDown(t.view.reset);
    late Repo repo;
    await t.runAsync(() async {
      repo = Repo(await openAppDb(databaseFactoryFfiNoIsolate, inMemoryDatabasePath));
      await repo.addProduct('Pizzas', d('350'));
      await repo.createCycle(const CommercialDate(2026, 12, 8));
    });

    await t.pumpWidget(ControlComercialApp(repo));
    await settle(t);
    expect(find.text('Ciclo 08/12 – 10/12/2026'), findsOneWidget);
    expect(find.text('Turnos'), findsOneWidget);

    await t.tap(find.text('Anotar'));
    await settle(t);
    await t.enterText(find.byType(TextField).last, '35 540');
    await t.tap(find.text('Aceptar'));
    await settle(t);
    expect(find.text(r'$35 540'), findsWidgets);

    await t.tap(find.text('Ventas'));
    await settle(t);
    await t.tap(find.text('Pizzas'));
    await settle(t);
    await t.tap(find.text('Pizzas'));
    await settle(t);
    expect(find.text(r'$700'), findsWidgets); // caja esperada
    await t.tap(find.text(r'Sobra $34 840'));
    await settle(t);
    expect(find.text('Posibles ventas sin anotar'), findsOneWidget);
    await t.tapAt(const Offset(10, 10));
    await settle(t);

    await t.tap(find.text('Inventario'));
    await settle(t);
    await t.enterText(find.byType(TextField).at(1), '40');
    await t.enterText(find.byType(TextField).at(3), '6');
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 700)));
    await settle(t);
    expect(find.text('46'), findsOneWidget);
    final v = await t.runAsync(() => repo.loadCycle(1));
    expect(v!.cycle.finalCount['1'], d('46'));

    await t.tap(find.text('Cierre'));
    await settle(t);
    expect(find.text('Copiar informe'), findsOneWidget);
    expect(find.text('Dinero recogido'), findsWidgets);
    expect(find.text('Cuadre por inventario'), findsOneWidget);
    expect(find.text('Dinero de Venta por día'), findsOneWidget);
    await t.runAsync(() => repo.db.close());
  });

  testWidgets('inventario final: lo escrito no se pierde al buscar, desplazar, cambiar de zona o de pestaña', (t) async {
    t.view.physicalSize = const Size(1080, 1800);
    t.view.devicePixelRatio = 2.5;
    addTearDown(t.view.reset);
    late Repo repo;
    await t.runAsync(() async {
      repo = Repo(await openAppDb(databaseFactoryFfiNoIsolate, inMemoryDatabasePath));
      for (var i = 10; i < 50; i++) {
        await repo.addProduct('Producto $i', d('100'));
      }
      await repo.createCycle(const CommercialDate(2026, 12, 20));
    });
    Finder cell(String product, int zone) =>
        find.descendant(of: find.ancestor(of: find.text(product), matching: find.byType(Row)).first, matching: find.byType(TextField)).at(zone);
    String shown(String product, int zone) => t.widget<TextField>(cell(product, zone)).controller!.text;
    Future<List<Dec?>?> saved(int id) async => (await t.runAsync(() => repo.loadCycle(1)))!.zoneCounts['final']?['$id'];

    await t.pumpWidget(ControlComercialApp(repo));
    await settle(t);
    await t.tap(find.text('Inventario'));
    await settle(t);

    // Buscar, contar y volver a buscar: la fila sigue con su número.
    Future<void> search(String q) async {
      await t.enterText(find.byType(TextField).first, q);
      await settle(t);
    }

    await search('25');
    await t.enterText(cell('Producto 25', 0), '40');
    await settle(t);
    await search('');
    await search('25');
    expect(shown('Producto 25', 0), '40');

    // Escribir otra zona no pone a cero la primera.
    await t.enterText(cell('Producto 25', 1), '6');
    await settle(t);
    expect(await saved(16), [d('40'), d('6'), null, null]);
    await search('');

    // Contar dos productos, desplazar hasta el final y volver.
    await t.enterText(cell('Producto 10', 0), '33');
    await t.enterText(cell('Producto 11', 0), '34');
    await settle(t);
    await t.drag(find.byType(ListView), const Offset(0, -6000));
    await settle(t);
    await t.drag(find.byType(ListView), const Offset(0, 6000));
    await settle(t);
    expect([shown('Producto 10', 0), shown('Producto 11', 0)], ['33', '34']);

    // Cambiar de pestaña sin esperar nada.
    await t.enterText(cell('Producto 11', 2), '7');
    await t.tap(find.text('Cierre'));
    await t.pump();
    await t.tap(find.text('Inventario'));
    await settle(t);
    expect(shown('Producto 11', 2), '7');

    // Cigarros sueltos sin el cero delante, coma final y un cero escrito.
    await t.enterText(cell('Producto 12', 0), ',15');
    await t.enterText(cell('Producto 13', 0), '12,');
    await t.enterText(cell('Producto 14', 3), '0');
    await settle(t);
    expect((await saved(3))![0], d('0,15'));
    expect((await saved(4))![0], d('12'));
    expect((await saved(5))![3], Dec.zero);
    await t.runAsync(() => repo.db.close());
  });

  testWidgets('importar inventario pegado, con vista previa y avisos', (t) async {
    t.view.physicalSize = const Size(1080, 2400);
    t.view.devicePixelRatio = 2.5;
    addTearDown(t.view.reset);
    late Repo repo;
    late int c;
    await t.runAsync(() async {
      repo = Repo(await openAppDb(databaseFactoryFfiNoIsolate, inMemoryDatabasePath));
      await repo.addProduct('Raspadura', d('100'));
      c = await repo.createCycle(const CommercialDate(2026, 12, 8));
    });
    await t.pumpWidget(MaterialApp(
        home: Builder(
            builder: (ctx) => TextButton(
                onPressed: () => Navigator.push(ctx, MaterialPageRoute<void>(builder: (_) => ImportScreen(repo, c))),
                child: const Text('abrir')))));
    await t.tap(find.text('abrir'));
    await settle(t);
    await t.enterText(find.byType(TextField), '800 - Cigarro Criollo de Caja - 23,55\n120 - Raspadura - 48\n100 - Raspadura - 0\nhola');
    await t.tap(find.text('Revisar'));
    await settle(t);
    expect(find.text('Producto nuevo'), findsOneWidget);
    expect(find.textContaining('¿producto distinto o cambio de precio?'), findsOneWidget);
    expect(find.text('Línea 4: hola'), findsOneWidget);
    expect(find.text('Importar 2'), findsOneWidget); // el dudoso y el ilegible quedan fuera
    await t.tap(find.text('Importar 2'));
    await settle(t);
    await t.tap(find.text('Importar').last);
    await settle(t);
    final v = await t.runAsync(() => repo.loadCycle(c));
    expect(v!.cycle.openingCount.values.toSet(), {d('23,55'), d('0')});
    expect(v.products.map((p) => p.name).toSet(), {'Raspadura', 'Cigarro Criollo de Caja'});

    await t.pumpWidget(MaterialApp(home: StatsScreen(repo)));
    await settle(t);
    await settle(t); // carga cada ciclo con varias consultas
    expect(find.textContaining('Datos incompletos'), findsOneWidget);
    await t.runAsync(() => repo.db.close());
  });

  testWidgets('mensaje de turno: dudas en el mismo flujo y confirmación', (t) async {
    t.view.physicalSize = const Size(1080, 2400);
    t.view.devicePixelRatio = 2.5;
    addTearDown(t.view.reset);
    late Repo repo;
    late int c;
    await t.runAsync(() async {
      repo = Repo(await openAppDb(databaseFactoryFfiNoIsolate, inMemoryDatabasePath));
      await repo.addProduct('Yogurt en Vaso', d('150'));
      c = await repo.createCycle(const CommercialDate(2026, 12, 8));
    });
    await t.pumpWidget(MaterialApp(
        home: Builder(
            builder: (ctx) => TextButton(
                onPressed: () =>
                    Navigator.push(ctx, MaterialPageRoute<void>(builder: (_) => MessageImportScreen(repo, c))),
                child: const Text('abrir')))));
    await t.tap(find.text('abrir'));
    await settle(t);
    await t.enterText(find.byType(TextField),
        '08/12 Nocturno\nEntradas: 105 Yogur\nReinversión: 105 Yogur por \$9 750\nEfectivo \$230\nDinero de Venta del turno \$9 980\nZ: 5');
    await t.tap(find.text('Interpretar'));
    await settle(t);
    expect(find.text('2 dudas'), findsOneWidget); // producto (x2 líneas, una respuesta) cuenta por línea
    await t.tap(find.byTooltip('Resolver').first);
    await settle(t);
    await t.tap(find.text('Yogurt en Vaso').last);
    await settle(t);
    expect(find.text('1 dudas'), findsOneWidget); // queda la cobertura
    await t.tap(find.byTooltip('Resolver').first);
    await settle(t);
    await t.tap(find.textContaining('Sí, en la entrada de 105'));
    await settle(t);
    await t.tap(find.text('Importar'));
    await settle(t);
    await t.tap(find.text('Importar').last);
    await settle(t);
    final v = await t.runAsync(() => repo.loadCycle(c));
    final s = v!.cycle.shift(const CommercialDate(2026, 12, 8), ShiftKind.nocturno)!;
    expect(Engine.shift(s).dineroVenta, d('9980'));
    expect(Engine.physicalIns(s).single.qty, d('105'));
    expect(s.unclassified.single.label, 'Z'); // pendiente, conservado
    expect((await t.runAsync(() => repo.lexicon()))!.products, {'yogur': '1'});
    await t.runAsync(() => repo.db.close());
  });
}
