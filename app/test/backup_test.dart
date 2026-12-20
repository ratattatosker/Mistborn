import 'dart:io';

import 'package:control_comercial/data/backup.dart';
import 'package:control_comercial/data/db.dart';
import 'package:control_comercial/data/repo.dart';
import 'package:control_core/control_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Dec d(String s) => Dec.parse(s);

void main() {
  sqfliteFfiInit();
  late Directory tmp;
  late BackupService bs;
  late Repo repo;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('cc_backup');
    final dbPath = p.join(tmp.path, 'app.db');
    bs = BackupService(databaseFactoryFfi, dbPath, p.join(tmp.path, 'copias'), keepAutomatic: 2);
    repo = Repo(await openAppDb(databaseFactoryFfi, dbPath));
  });
  tearDown(() async {
    await repo.db.close();
    await tmp.delete(recursive: true);
  });

  test('copia, cambio, restauración real y copia previa automática', () async {
    final pid = await repo.addProduct('Pizzas', d('350'));
    final c = await repo.createCycle(const CommercialDate(2026, 12, 8));
    await repo.setCount(c, pid, 'inicial', d('0,5'));
    final f = await bs.create(repo.db, 'Mi copia');
    expect(p.basename(f.path), startsWith('manual_'));

    await repo.addProduct('Yogurt', d('150'));
    await repo.setCount(c, pid, 'inicial', d('9'));

    final (ok, bad) = await bs.list();
    expect(bad, isEmpty);
    expect(ok.single.products, 1);
    expect(ok.single.cycles, 1);
    expect(ok.single.reason, 'mi-copia');

    repo.db = await bs.restore(repo.db, f);
    expect((await repo.products()).map((x) => x.name), ['Pizzas']);
    expect((await repo.loadCycle(c)).cycle.openingCount['$pid'], d('0,5'));
    final (after, _) = await bs.list();
    expect(after.where((b) => b.automatic && b.products == 2), hasLength(1)); // la base previa quedó guardada
  });

  test('copia dañada se rechaza y la base activa sigue intacta', () async {
    await repo.addProduct('Pizzas', d('350'));
    await Directory(bs.dir).create(recursive: true);
    final junk = File(p.join(bs.dir, 'manual_2026-12-19T10-00-00_rota.db'))..writeAsStringSync('no es sqlite');
    final (ok, bad) = await bs.list();
    expect(ok, isEmpty);
    expect(bad.single.$1.path, junk.path);
    await expectLater(bs.restore(repo.db, junk), throwsA(anything));
    expect((await repo.products()).single.name, 'Pizzas');
  });

  test('retención: solo las automáticas más recientes', () async {
    await bs.create(repo.db, 'manual');
    for (var i = 0; i < 4; i++) {
      await bs.create(repo.db, 'auto $i', automatic: true);
    }
    final (ok, _) = await bs.list();
    expect(ok.where((b) => b.automatic), hasLength(2));
    expect(ok.where((b) => !b.automatic), hasLength(1));
  });

  test('importar conteos: crea productos nuevos en una transacción', () async {
    final pid = await repo.addProduct('Raspadura', d('100'));
    final c = await repo.createCycle(const CommercialDate(2026, 12, 8));
    await repo.importCounts(c, 'inicial', [
      (productId: pid, name: 'Raspadura', price: d('100'), qty: d('0')),
      (productId: null, name: 'Raspadura', price: d('120'), qty: d('48')),
    ]);
    final v = await repo.loadCycle(c);
    expect(v.products, hasLength(2));
    expect(v.reports.finalInventoryLines(v.cycle), isNotEmpty);
    expect(v.cycle.openingCount.values.toSet(), {d('0'), d('48')});
    await expectLater(
        repo.importCounts(c, 'inicial', [
          (productId: pid, name: 'Raspadura', price: d('100'), qty: d('1')),
          (productId: pid, name: 'Raspadura', price: d('100'), qty: d('2')),
        ]),
        throwsStateError);
  });
}
