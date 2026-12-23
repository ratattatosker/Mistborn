import 'package:control_comercial/data/db.dart';
import 'package:control_comercial/data/repo.dart';
import 'package:control_comercial/data/seed.dart';
import 'package:control_core/control_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Dec d(String s) => Dec.parse(s);
const day1 = CommercialDate(2026, 12, 8);

void main() {
  sqfliteFfiInit();
  late Repo repo;
  late String path;

  setUp(() async {
    path = inMemoryDatabasePath;
    repo = Repo(await openAppDb(databaseFactoryFfi, path));
  });
  tearDown(() => repo.db.close());

  test('flujo manual completo: abrir, registrar, cerrar, heredar, reabrir', () async {
    final criollo = await repo.addProduct('Cigarro Criollo de Caja', d('1000'));
    final pizzas = await repo.addProduct('Pizzas', d('350'));

    final c1 = await repo.createCycle(day1);
    await repo.setCount(c1, criollo, 'inicial', d('0,30'));
    await repo.setCount(c1, pizzas, 'inicial', d('10'));
    var v = await repo.loadCycle(c1);
    expect(v.shifts, hasLength(6));
    final s = [for (final x in v.shifts) x.id];

    // 08/12 matutino
    await repo.updateShift(s[0], cash: d('35 540'), worker: 'Ana');
    await repo.addExpense(s[0], 'Frank', d('2 700'));
    await repo.addReinvestment(s[0], criollo, d('1'), d('600')); // sin entrada: es la entrada
    final e = await repo.addEntry(s[0], pizzas, d('135'));
    await repo.addLoss(s[0], pizzas, d('3'));
    // 09/12 matutino: cambio global y luego entrada a precio nuevo
    await repo.addPriceChange(s[2], criollo, await repo.currentPrice(criollo), d('800'), countAtChange: d('0,80'));
    final c26 = await repo.addEntry(s[2], criollo, d('26'));
    await repo.addReinvestment(s[2], criollo, d('10'), d('5 000'), coveredByEntryId: c26);
    await repo.addLoss(s[2], criollo, d('0,5'));
    await repo.addNote(s[2], 'S', '1 400,5', concept: 'Salario');
    expect(await repo.currentPrice(criollo), d('800'));
    expect(await repo.entriesOf(s[0], pizzas), [(e, '135')]);

    v = await repo.loadCycle(c1);
    expect(Engine.shift(v.cycle.shifts[0]).dineroVenta, d('38 840'));
    expect(Engine.theoreticalBalance('$criollo', v.cycle.openingCount['$criollo'], v.cycle.shifts), d('26,80'));

    // Avisa de lo que falta, pero no impide cerrar (D-11).
    final missing = await repo.missingToClose(v);
    expect(missing.where((m) => m.text.contains('falta el efectivo')), hasLength(5));
    expect(missing.where((m) => m.text == 'Falta el inventario final'), hasLength(1));

    for (final id in s.skip(1)) {
      await repo.updateShift(id, noActivity: true);
    }
    await repo.setCount(c1, criollo, 'final', d('23,55'));
    await repo.setCount(c1, pizzas, 'final', d('46'));
    final report = await repo.closeCycle(c1);
    expect(report, contains(r'- Cigarro Criollo de Caja: de $1 000 a $800.'));
    expect(report, contains('800 - Cigarro Criollo de Caja - 23,55'));
    expect(report, contains('- 1 Cigarro Criollo de Caja\n'));
    expect(report, contains('- 26 Cigarro Criollo de Caja'));
    expect(await repo.reportRevisions(c1), hasLength(1));

    // Cerrado: se puede corregir igualmente (D-11).
    final extra = await repo.addEntry(s[0], pizzas, d('1'));
    await repo.deleteLine(Line('movements', extra, 'entrada', ''));

    // Reabrir (motivo opcional), corregir y volver a cerrar: nueva revisión.
    await repo.reopenCycle(c1);
    await repo.setCount(c1, pizzas, 'final', d('45'));
    await repo.closeCycle(c1);
    expect(await repo.reportRevisions(c1), hasLength(2));

    // Ciclo siguiente: su inicial ES el final anterior y hereda el precio vigente.
    await expectLater(repo.createCycle(const CommercialDate(2026, 12, 10)), throwsStateError);
    final c2 = await repo.createCycle(const CommercialDate(2026, 12, 11));
    final v2 = await repo.loadCycle(c2);
    expect(v2.cycle.openingCount['$criollo'], d('23,55'));
    expect(v2.cycle.openingCount['$pizzas'], d('45'));
    expect(v2.products.firstWhere((p) => p.id == '$criollo').initialPrice, d('800'));
    // Corregir el inicial corrige el final del anterior.
    await repo.setCount(c2, pizzas, 'inicial', d('44'));
    expect((await repo.loadCycle(c1)).cycle.finalCount['$pizzas'], d('44'));
    // Borrar el anterior: el siguiente se queda con una copia de su inicial.
    await repo.deleteCycle(c1);
    final v3 = await repo.loadCycle(c2);
    expect(v3.row.previousId, isNull);
    expect(v3.cycle.openingCount['$pizzas'], d('44'));
  });

  test('ventas anotadas: suma por toques, fija, borra y caja esperada', () async {
    final criollo = await repo.addProduct('Cigarro Criollo de Caja', d('800'), step: d('0,05'));
    final c = await repo.createCycle(day1);
    final s = (await repo.loadCycle(c)).shifts.first.id;
    final unit = (await repo.products()).single.unit;
    for (var i = 0; i < 3; i++) {
      await repo.addSale(s, criollo, unit);
    }
    await repo.updateShift(s, cash: d('200'));
    var v = await repo.loadCycle(c);
    expect(v.cycle.shifts.first.sales.single.qty, d('0,15'));
    final cash = ShiftCash.of(v.cycle.shifts.first, v.catalog, v.cycle.shifts);
    expect(cash.expected, d('120'));
    expect(cash.difference, d('80')); // sobran 2 cigarros
    expect(await repo.saleRank(), {'$criollo': 1});
    await repo.setSale(s, criollo, Dec.zero);
    v = await repo.loadCycle(c);
    expect(v.cycle.shifts.first.sales, isEmpty);
  });

  test('venta tras un cambio de precio en el mismo turno usa el precio nuevo', () async {
    final p = await repo.addProduct('Pizzas', d('100'));
    final c = await repo.createCycle(day1);
    final s = (await repo.loadCycle(c)).shifts.first.id;
    await repo.addPriceChange(s, p, d('100'), d('120'));
    await repo.addSale(s, p, d('1'));
    final v = await repo.loadCycle(c);
    expect(ShiftCash.of(v.cycle.shifts.first, v.catalog, v.cycle.shifts).noted, d('120'));
  });

  test('conteo por zonas: total = suma, vacío = 0, cada celda por separado', () async {
    final a = await repo.addProduct('Pizzas', d('100'));
    final b = await repo.addProduct('Yogurt', d('120'));
    final c = await repo.createCycle(day1);
    // Varias celdas a la vez, sin esperar: ninguna pisa a otra.
    await Future.wait([
      repo.setZone(c, a, 'final', 0, d('2')),
      repo.setZone(c, a, 'final', 2, d('3')),
      repo.setZone(c, a, 'final', 3, d('0,5')),
    ]);
    var v = await repo.loadCycle(c);
    expect(v.cycle.finalCount, {'$a': d('5,5'), '$b': Dec.zero});
    expect(v.zoneCounts['final']!['$a'], [d('2'), null, d('3'), d('0,5')]);

    // Un total importado se conserva en Estante al escribir otra zona.
    await repo.setCount(c, b, 'final', d('10'));
    await repo.setZone(c, b, 'final', 3, d('4'));
    v = await repo.loadCycle(c);
    expect(v.cycle.finalCount['$b'], d('14'));
    expect(v.zoneCounts['final']!['$b'], [d('10'), null, null, d('4')]);

    // Borrar todas las celdas deja el ciclo sin conteo; el cero escrito cuenta.
    for (final (p, z) in [(a, 0), (a, 2), (a, 3), (b, 0), (b, 3)]) {
      await repo.setZone(c, p, 'final', z, null);
    }
    expect((await repo.loadCycle(c)).cycle.finalCount, isEmpty);
    await repo.setZone(c, a, 'final', 1, Dec.zero);
    v = await repo.loadCycle(c);
    expect(v.cycle.finalCount, {'$a': Dec.zero, '$b': Dec.zero});
    expect(v.zoneCounts['final']!['$a'], [null, Dec.zero, null, null]);
  });

  test('ventas: toques seguidos sin esperar suman todos', () async {
    final p = await repo.addProduct('Pizzas', d('350'));
    final c = await repo.createCycle(day1);
    final s = (await repo.loadCycle(c)).shifts.first.id;
    await Future.wait([for (var i = 0; i < 5; i++) repo.addSale(s, p, d('1'))]);
    expect((await repo.loadCycle(c)).shifts.first.shift.sales.single.qty, d('5'));
  });

  test('corregir precio cambia el tramo vigente; borrar producto borra lo suyo', () async {
    final p = await repo.addProduct('Criollo', d('1000'));
    final c = await repo.createCycle(day1);
    final s = (await repo.loadCycle(c)).shifts;
    await repo.correctPrice(p, d('1100')); // sin cambios: corrige el inicial
    expect(await repo.currentPrice(p), d('1100'));
    await repo.addPriceChange(s[2].id, p, d('1100'), d('800'));
    await repo.correctPrice(p, d('850')); // corrige el último tramo, no el anterior
    var v = await repo.loadCycle(c);
    expect(v.cycle.shifts[2].priceChanges.single.oldPrice, d('1100'));
    expect(v.cycle.shifts[2].priceChanges.single.newPrice, d('850'));
    await repo.addEntry(s[0].id, p, d('3'));
    await repo.addSale(s[0].id, p, d('1'));
    await repo.setCount(c, p, 'final', d('1'));
    await repo.deleteProduct(p);
    v = await repo.loadCycle(c);
    expect(await repo.products(), isEmpty);
    expect([for (final x in v.shifts) ...x.lines], isEmpty);
    expect(v.cycle.shifts.first.sales, isEmpty);
  });

  test('renombrar conserva el historial; borrar línea; sin conteo no hay final', () async {
    final p = await repo.addProduct('Yogur', d('150'));
    final c = await repo.createCycle(day1);
    final v = await repo.loadCycle(c);
    await repo.addEntry(v.shifts[0].id, p, d('105'));
    await repo.updateProduct(p, name: 'Yogurt en Vaso');
    var v2 = await repo.loadCycle(c);
    expect(v2.shifts[0].lines.single.text, '105 Yogurt en Vaso');
    await repo.deleteLine(v2.shifts[0].lines.single);
    await repo.setCount(c, p, 'final', d('5'));
    await repo.setCount(c, p, 'final', null);
    v2 = await repo.loadCycle(c);
    expect(v2.shifts[0].lines, isEmpty);
    expect(v2.cycle.finalCount, isEmpty);
    expect(v2.reports.finalInventoryLines(v2.cycle).single, '150 - Yogurt en Vaso - sin conteo físico');
  });

  test('las claves foráneas están activas', () async {
    final c = await repo.createCycle(day1);
    final v = await repo.loadCycle(c);
    await expectLater(repo.addEntry(v.shifts[0].id, 999, d('1')), throwsA(anything));
  });

  test('precarga: inventario inicial real una sola vez', () async {
    await seedIfEmpty(repo, today: DateTime(2026, 12, 21));
    await seedIfEmpty(repo);
    final ps = await repo.products();
    expect(ps.length, 41);
    expect((await repo.cycles()).length, 1);
    final v = (await repo.loadCycle((await repo.cycles()).single.id));
    final criollo = v.products.firstWhere((p) => p.name == 'Cigarro Criollo de Caja');
    expect(criollo.unit, Dec.parse('0,05'));
    expect(v.cycle.openingCount[criollo.id], Dec.parse('20,15'));
    expect(v.products.firstWhere((p) => p.name == 'Raspadura').initialPrice, Dec.parse('120'));
  });
}
