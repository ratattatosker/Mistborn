import 'dart:io';

import 'package:control_comercial/data/db.dart';
import 'package:control_comercial/data/repo.dart';
import 'package:control_core/control_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Dec d(String s) => Dec.parse(s);

const msg = '''[10/12/26, 07:40] Ana: Informe matutino 09/12
Entradas: 108 Pizzas; 26 Cajas de Cigarro Criollo (precio \$800)
Bajas: 0,5 Cigarro Criollo de Caja; 3 Pizzas
Gasto: Frank \$2 160
Reinversión: 10 Cajas de Criollo por \$5 000
Cambio de precio: Cigarro Criollo de Caja de 1000 a 800 (0,80)
Efectivo \$20 850
TV \$28 010
S: 1 400,5''';

void main() {
  sqfliteFfiInit();

  test('migración v1 → v2 conserva los datos', () async {
    final dir = await Directory.systemTemp.createTemp('cc_mig');
    final path = p.join(dir.path, 'a.db');
    final v1 = await openAppDb(databaseFactoryFfi, path, version: 1);
    await v1.insert('products', {'name': 'Pizzas', 'initial_price': '350'});
    await v1.close();
    final v2 = Repo(await openAppDb(databaseFactoryFfi, path));
    expect((await v2.products()).single.name, 'Pizzas');
    expect(await v2.lexicon().then((l) => l.products), isEmpty);
    await v2.db.close();
    await dir.delete(recursive: true);
  });

  test('importar mensaje: procedencia, alias aprendidos, duplicado y deshacer', () async {
    final repo = Repo(await openAppDb(databaseFactoryFfi, inMemoryDatabasePath));
    final pizzas = await repo.addProduct('Pizzas', d('350'));
    final criollo = await repo.addProduct('Cigarro Criollo de Caja', d('1000'));
    final c = await repo.createCycle(const CommercialDate(2026, 12, 8));
    var v = await repo.loadCycle(c);
    final shift = v.shifts.firstWhere((s) => s.shift.date == const CommercialDate(2026, 12, 9) && s.shift.kind == ShiftKind.matutino);
    await repo.addLoss(shift.id, pizzas, d('3')); // ya registrado a mano
    v = await repo.loadCycle(c);
    final current = v.shifts.firstWhere((x) => x.id == shift.id).shift;

    final catalog = [for (final x in await repo.products()) CatalogEntry('${x.id}', x.name, x.initialPrice)];
    var md = interpretMessage(msg, catalog: catalog, lexicon: await repo.lexicon(), defaultYear: 2026);
    checkAgainstShift(md, current);
    expect(md.items.firstWhere((x) => x.kind == DraftKind.baja && x.productId == '$pizzas').doubt, Doubt.duplicate);

    // Respuestas del usuario, guardando lo aprendido.
    assignProduct(md, 'Cajas de Cigarro Criollo', '$criollo');
    assignProduct(md, 'Cajas de Criollo', '$criollo');
    await repo.learnAlias('producto', 'Cajas de Criollo', '$criollo');
    await repo.learnAlias('producto', 'Cajas de Cigarro Criollo', '$criollo');
    final r = md.items.firstWhere((x) => x.kind == DraftKind.reinversion);
    r
      ..coveredBy = md.items.firstWhere((x) => x.kind == DraftKind.entrada && x.productId == '$criollo')
      ..coverageDecided = true
      ..doubt = Doubt.none;
    final tv = md.items.firstWhere((x) => x.label == 'TV');
    applyConcept(tv, 'dv_turno');
    await repo.learnAlias('concepto', 'TV', 'dv_turno');
    // «S» se deja pendiente: se guarda como dato sin clasificar.
    expect(md.blocking, isEmpty);

    final bid = await repo.importMessage(shift.id, md);
    v = await repo.loadCycle(c);
    final s = v.cycle.shift(const CommercialDate(2026, 12, 9), ShiftKind.matutino)!;
    expect(Engine.shift(s).dineroVenta, d('28010'));
    expect(s.losses.where((l) => l.productId == '$pizzas'), hasLength(1)); // el duplicado no entró
    expect(s.reported.single.value, d('28010'));
    expect(Reconciler.financial(v.cycle).where((i) => i.problem.contains('distinta')), isEmpty);
    expect(s.unclassified.single.label, 'S');
    expect(s.unclassified.single.value, '1 400,5');
    expect(await repo.currentPrice(criollo), d('800'));
    final batches = await repo.imports(c);
    expect(batches.single.sender, 'Ana');
    expect(batches.single.source, msg);
    expect(batches.single.receivedAt, DateTime(2026, 12, 10, 7, 40));
    final line = (await repo.db.query('movements', where: 'batch_id = ? AND type = ?', whereArgs: [bid, 'reinversion'])).single;
    expect(line['source_line'], 5);
    expect(line['covered_by'], isNotNull);

    // El mismo texto otra vez se detecta.
    expect(await repo.alreadyImported('$msg\n'), isNotNull);
    // Lo aprendido se aplica en la siguiente importación.
    md = interpretMessage(msg, catalog: catalog, lexicon: await repo.lexicon(), defaultYear: 2026);
    expect(md.items.where((x) => x.doubt == Doubt.product), isEmpty);
    expect(md.items.firstWhere((x) => x.label == 'TV').kind, DraftKind.reportado);

    // Deshacer devuelve el turno a como estaba.
    await repo.undoImport(bid);
    v = await repo.loadCycle(c);
    final back = v.cycle.shift(const CommercialDate(2026, 12, 9), ShiftKind.matutino)!;
    expect(back.cash, isNull);
    expect(back.losses, hasLength(1));
    expect(back.entries, isEmpty);
    expect(back.reported, isEmpty);
    expect(await repo.alreadyImported(msg), isNull);
    expect(await repo.aliases(), hasLength(3)); // lo aprendido se conserva
    await repo.db.close();
  });
}
