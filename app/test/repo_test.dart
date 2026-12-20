import 'package:control_comercial/data/db.dart';
import 'package:control_comercial/data/repo.dart';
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

    // No cierra: faltan efectivos y conteos finales.
    final missing = await repo.missingToClose(v);
    expect(missing.where((m) => m.text.contains('falta el efectivo')), hasLength(5));
    expect(missing.where((m) => m.text.startsWith('Sin conteo final')), hasLength(2));
    await expectLater(repo.closeCycle(c1), throwsStateError);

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

    // Cerrado: no admite cambios.
    await expectLater(repo.addEntry(s[0], pizzas, d('1')), throwsStateError);

    // Reabrir, corregir y volver a cerrar: nueva revisión, la anterior se conserva.
    await expectLater(repo.reopenCycle(c1, ' '), throwsArgumentError);
    await repo.reopenCycle(c1, 'Conteo de pizzas mal escrito');
    await repo.setCount(c1, pizzas, 'final', d('45'));
    await repo.closeCycle(c1);
    expect(await repo.reportRevisions(c1), hasLength(2));

    // Ciclo siguiente: hereda el conteo final y el precio vigente.
    await expectLater(repo.createCycle(const CommercialDate(2026, 12, 10)), throwsStateError);
    final c2 = await repo.createCycle(const CommercialDate(2026, 12, 11));
    final v2 = await repo.loadCycle(c2);
    expect(v2.cycle.openingCount['$criollo'], d('23,55'));
    expect(v2.cycle.openingCount['$pizzas'], d('45'));
    expect(v2.products.firstWhere((p) => p.id == '$criollo').initialPrice, d('800'));
    await expectLater(repo.reopenCycle(c1, 'x'), throwsStateError);
    await expectLater(repo.deleteCycle(c1), throwsStateError);
  });

  test('renombrar conserva el historial; borrar línea; conteo desconocido no es cero', () async {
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
}
