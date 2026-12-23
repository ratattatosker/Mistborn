import 'dart:io';

import 'package:control_comercial/data/backup.dart';
import 'package:control_comercial/data/db.dart';
import 'package:control_comercial/data/repo.dart';
import 'package:control_core/control_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Dec d(String s) => Dec.parse(s);

Future<List<CatalogEntry>> catalogOf(Repo r) async =>
    [for (final x in await r.products()) CatalogEntry('${x.id}', x.name, await r.currentPrice(x.id))];

void main() {
  sqfliteFfiInit();
  late Directory tmp;
  setUp(() async => tmp = await Directory.systemTemp.createTemp('cc_acc'));
  tearDown(() => tmp.delete(recursive: true));

  test('AC-15: una copia se restaura en una instalación limpia con todos los registros', () async {
    final pathA = p.join(tmp.path, 'a', 'app.db');
    await Directory(p.dirname(pathA)).create();
    final a = Repo(await openAppDb(databaseFactoryFfi, pathA),
        backups: BackupService(databaseFactoryFfi, pathA, p.join(tmp.path, 'a', 'copias')));
    final pid = await a.addProduct('Pizzas', d('350'));
    final c = await a.createCycle(const CommercialDate(2026, 12, 8));
    final s = (await a.loadCycle(c)).shifts.first.id;
    await a.updateShift(s, cash: d('35 540'), worker: 'Ana');
    await a.addEntry(s, pid, d('0,5'));
    await a.addExpense(s, 'Frank', d('2 700'));
    await a.learnAlias('producto', 'pizza', '$pid', person: 'Ana');
    final f = await a.backups!.create(a.db, 'para otro móvil');
    final before = (await a.loadCycle(c)).reports.cycleClose((await a.loadCycle(c)).cycle);
    await a.db.close();

    // Otro móvil: base nueva y vacía.
    final pathB = p.join(tmp.path, 'b', 'app.db');
    await Directory(p.dirname(pathB)).create();
    final bsB = BackupService(databaseFactoryFfi, pathB, p.join(tmp.path, 'b', 'copias'));
    final b = Repo(await openAppDb(databaseFactoryFfi, pathB), backups: bsB);
    expect(await b.products(), isEmpty);
    final info = await bsB.adopt(await f.readAsBytes());
    b.db = await bsB.restore(b.db, info.file);
    final v = await b.loadCycle(c);
    expect(v.reports.cycleClose(v.cycle), before);
    expect(v.shifts.first.shift.worker, 'Ana');
    expect(v.shifts.first.shift.entries.single.qty, d('0,5'));
    expect((await b.aliases()).single.person, 'ana');
    await b.db.close();
  });

  test('un archivo que no es copia se rechaza y no queda en la lista', () async {
    final path = p.join(tmp.path, 'app.db');
    final bs = BackupService(databaseFactoryFfi, path, p.join(tmp.path, 'copias'));
    final r = Repo(await openAppDb(databaseFactoryFfi, path), backups: bs);
    await expectLater(bs.adopt('hola'.codeUnits), throwsA(anything));
    expect((await bs.list()).$1, isEmpty);
    expect((await bs.list()).$2, isEmpty);
    await r.db.close();
  });

  test('equivalencias por persona prevalecen sobre las globales y no se mezclan', () async {
    final r = Repo(await openAppDb(databaseFactoryFfi, inMemoryDatabasePath));
    await r.learnAlias('concepto', 'TV', 'dv_turno');
    await r.learnAlias('concepto', 'TV', 'efectivo', person: 'Ana');
    await r.learnAlias('concepto', 'S', 'nota:Salario', person: 'Ana');
    expect((await r.lexicon()).concepts, {'tv': 'dv_turno'});
    expect((await r.lexicon(person: 'ana')).concepts, {'tv': 'efectivo', 's': 'nota:Salario'});
    expect((await r.lexicon(person: 'Pedro')).concepts, {'tv': 'dv_turno'});
    expect(await r.aliases(), hasLength(3));
    await r.db.close();
  });

  test('prioridad: formato sobre persona y persona sobre global; conflicto detectable', () async {
    final r = Repo(await openAppDb(databaseFactoryFfi, inMemoryDatabasePath));
    const f = 'efectivo · tv';
    await r.learnAlias('concepto', 'TV', 'dv_dia');
    await r.learnAlias('concepto', 'TV', 'efectivo', person: 'Ana');
    await r.learnAlias('concepto', 'TV', 'dv_turno', format: f);
    expect((await r.lexicon(person: 'Ana', format: f)).concepts['tv'], 'dv_turno');
    expect((await r.lexicon(person: 'Ana', format: f)).origin['concepto:tv'], 'del formato «$f»');
    expect((await r.lexicon(person: 'Ana', format: 'otro')).concepts['tv'], 'efectivo');
    expect((await r.lexicon(person: 'Pedro', format: 'otro')).concepts['tv'], 'dv_dia');
    expect((await r.lexicon(person: 'Pedro')).origin['concepto:tv'], 'para todos');
    expect(await r.aliasTarget('concepto', 'tv', person: 'ana'), 'efectivo');
    expect(await r.aliasTarget('concepto', 'tv', format: 'otro'), isNull);
    expect((await r.aliases()).map((a) => a.format).toSet(), {'', f});
    await r.db.close();
  });

  test('migración v6 → v7 conserva los conteos ya guardados', () async {
    final path = p.join(tmp.path, 'm6.db');
    final v6 = Repo(await openAppDb(databaseFactoryFfi, path, version: 6));
    final a = await v6.addProduct('Pizzas', d('350')), b = await v6.addProduct('Yogurt', d('150'));
    final c = await v6.createCycle(const CommercialDate(2026, 12, 20));
    for (final (id, est, frio, qty) in [(a, '40', '6.5', '46.5'), (b, '0', '0', '0')]) {
      await v6.db.insert('counts', {
        'cycle_id': c, 'product_id': id, 'kind': 'final', 'qty': qty, //
        'estante': est, 'exhibicion': '0', 'venta': '0', 'frio': frio,
      });
    }
    await v6.db.close();
    final r = Repo(await openAppDb(databaseFactoryFfi, path));
    final v = await r.loadCycle(c);
    expect(v.cycle.finalCount, {'$a': d('46,5'), '$b': Dec.zero});
    expect(v.zoneCounts['final']!['$a'], [d('40'), null, null, d('6,5')]);
    await r.db.close();
  });

  test('migración v3 → v4 conserva persona y deja las reglas para cualquier formato', () async {
    final path = p.join(tmp.path, 'm3.db');
    final v3 = await openAppDb(databaseFactoryFfi, path, version: 3);
    await v3.insert('aliases', {
      'kind': 'concepto', 'text_norm': 'tv', 'original': 'TV', 'target': 'efectivo', 'created_at': 'x', 'person': 'ana'
    });
    await v3.close();
    final r = Repo(await openAppDb(databaseFactoryFfi, path));
    final a = (await r.aliases()).single;
    expect((a.person, a.format), ('ana', ''));
    expect((await r.lexicon(person: 'Ana', format: 'x · y')).concepts, {'tv': 'efectivo'});
    await r.db.close();
  });

  test('migración v2 → v3 conserva las equivalencias como globales', () async {
    final path = p.join(tmp.path, 'm.db');
    final v2 = await openAppDb(databaseFactoryFfi, path, version: 2);
    await v2.insert('aliases',
        {'kind': 'concepto', 'text_norm': 'tv', 'original': 'TV', 'target': 'dv_turno', 'created_at': 'x'});
    await v2.close();
    final r = Repo(await openAppDb(databaseFactoryFfi, path));
    expect((await r.lexicon(person: 'Ana')).concepts, {'tv': 'dv_turno'});
    await r.db.close();
  });

  test('mensajes desordenados van a su turno; importación fallida no deja restos', () async {
    final r = Repo(await openAppDb(databaseFactoryFfi, inMemoryDatabasePath));
    await r.addProduct('Pizzas', d('350'));
    final c = await r.createCycle(const CommercialDate(2026, 12, 8));
    final v = await r.loadCycle(c);
    int shiftOf(MessageDraft m) => v.shifts.firstWhere((s) => s.shift.date == m.date && s.shift.kind == m.kind).id;

    final later = interpretMessage('[10/12/26, 20:00] Ana: 10/12 nocturno\nEfectivo 300',
        catalog: await catalogOf(r), defaultYear: 2026);
    final earlier = interpretMessage('[10/12/26, 21:00] Ana: 09/12 matutino\nEfectivo 100\nBajas: 2 Pizzas',
        catalog: await catalogOf(r), defaultYear: 2026);
    await r.importMessage(shiftOf(later), later);
    await r.importMessage(shiftOf(earlier), earlier);
    final w = await r.loadCycle(c);
    expect(w.cycle.shift(const CommercialDate(2026, 12, 10), ShiftKind.nocturno)!.cash, d('300'));
    expect(w.cycle.shift(const CommercialDate(2026, 12, 9), ShiftKind.matutino)!.cash, d('100'));

    // Reinversión vinculada a una entrada que luego se excluye: falla y no guarda nada.
    final bad = interpretMessage('08/12 matutino\nEntradas: 5 Pizzas\nReinversión: 5 Pizzas por 100\nEfectivo 50',
        catalog: await catalogOf(r), defaultYear: 2026);
    final entry = bad.items.first, reinv = bad.items[1];
    reinv
      ..coveredBy = entry
      ..coverageDecided = true
      ..doubt = Doubt.none;
    entry.include = false;
    await expectLater(r.importMessage(shiftOf(bad), bad), throwsStateError);
    final x = await r.loadCycle(c);
    final s = x.cycle.shift(const CommercialDate(2026, 12, 8), ShiftKind.matutino)!;
    expect(s.cash, isNull);
    expect(s.reinvestments, isEmpty);
    expect(await r.imports(c), hasLength(2));
    // Reintento corregido: entra entero.
    entry.include = true;
    await r.importMessage(shiftOf(bad), bad);
    expect((await r.loadCycle(c)).cycle.shift(const CommercialDate(2026, 12, 8), ShiftKind.matutino)!.cash, d('50'));
    await r.db.close();
  });
}
