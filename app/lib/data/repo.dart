import 'dart:convert';

import 'package:control_core/control_core.dart';
import 'package:sqflite_common/sqlite_api.dart';

import 'backup.dart';

String dateKey(CommercialDate d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

CommercialDate parseDate(String s) {
  final [y, m, d] = s.split('-').map(int.parse).toList();
  return CommercialDate(y, m, d);
}

CommercialDate addDays(CommercialDate d, int n) {
  final t = DateTime.utc(d.year, d.month, d.day + n);
  return CommercialDate(t.year, t.month, t.day);
}

Dec? _dec(Object? v) => v == null ? null : Dec.parse(v as String);

/// Huella del texto importado (dos FNV-1a de 32 bits) para detectar el mismo
/// mensaje importado dos veces. Ignora diferencias de espacios.
String sourceHash(String s) {
  final bytes = utf8.encode(s.trim().replaceAll(RegExp(r'\s+'), ' '));
  int fnv(int seed) {
    var h = seed;
    for (final b in bytes) {
      h = ((h ^ b) * 0x01000193) & 0xFFFFFFFF;
    }
    return h;
  }

  return fnv(0x811c9dc5).toRadixString(16).padLeft(8, '0') + fnv(0x050c5d1f).toRadixString(16).padLeft(8, '0');
}

const _scopeLabel = {'shift': 'del turno', 'day': 'del día', 'cycle': 'del ciclo'};
const _conceptLabel = {'dineroVenta': 'Dinero de Venta', 'dineroRecogido': 'Dinero recogido'};

class ImportBatchRow {
  final int id, shiftId, records;
  final DateTime createdAt;
  final DateTime? receivedAt;
  final String? sender;
  final String source;
  final Shift shift;
  const ImportBatchRow(
      this.id, this.shiftId, this.records, this.createdAt, this.receivedAt, this.sender, this.source, this.shift);
}

class AliasRow {
  final int id;
  final String kind, original, target, person, format; // '' = para todos / cualquier formato
  const AliasRow(this.id, this.kind, this.original, this.target, this.person, this.format);
}

class ProductRow {
  final int id;
  final String name;
  final Dec initialPrice;
  final bool active;
  final Dec? step;
  const ProductRow(this.id, this.name, this.initialPrice, this.active, [this.step]);
  Dec get unit => step ?? Dec.int(1);
}

/// Zonas del conteo físico (D-11). El total es su suma.
const zones = ['estante', 'exhibicion', 'venta', 'frio'];
const zoneLabels = ['Estante', 'Exhibición', 'Venta', 'Frío'];

class CycleRow {
  final int id;
  final CommercialDate start;
  final int days;
  final String status;
  final int? previousId;
  const CycleRow(this.id, this.start, this.days, this.status, this.previousId);
  bool get closed => status == 'cerrado';
  CommercialDate get end => addDays(start, days - 1);
}

/// Línea editable de un turno, con su tabla e id para poder borrarla.
class Line {
  final String table; // movements | expenses | notes
  final int id;
  final String type; // entrada | baja | reinversion | precio | gasto | nota
  final String text;
  final bool mirror; // entrada que refleja una reinversión no incluida en otra entrada
  final String label, value; // lo mismo que [text] en dos partes, para alinear la cifra
  const Line(this.table, this.id, this.type, this.text, {this.mirror = false, String? label, this.value = ''}) : label = label ?? text;
}

class ShiftView {
  final int id;
  final Shift shift;
  final List<Line> lines;
  const ShiftView(this.id, this.shift, this.lines);
}

/// Ciclo cargado: el [cycle] del núcleo para calcular, filas para editar.
class CycleView {
  final CycleRow row;
  final Cycle cycle;
  final List<ShiftView> shifts;
  final List<Product> products; // precio inicial = vigente al abrir el ciclo

  /// Zonas por conteo ('inicial' | 'final') y producto; null = celda vacía.
  final Map<String, Map<String, List<Dec?>>> zoneCounts;
  const CycleView(this.row, this.cycle, this.shifts, this.products, [this.zoneCounts = const {}]);
  Map<String, Product> get catalog => {for (final p in products) p.id: p};
  Reports get reports => Reports(products);
}

/// Requisito que falta para cerrar un ciclo.
class Missing {
  final String text;
  const Missing(this.text);
  @override
  String toString() => text;
}

class Repo {
  /// No es final: restaurar una copia sustituye la base abierta.
  Database db;
  /// Si existe, se hace una copia automática antes de cada operación de
  /// alto impacto (cerrar, reabrir, importar).
  final BackupService? backups;
  Repo(this.db, {this.backups});

  Future<void> _autoBackup(String reason) async => backups?.create(db, reason, automatic: true);

  // ---------- Ajustes ----------

  Future<String?> setting(String key) async {
    final r = await db.query('settings', where: 'key = ?', whereArgs: [key]);
    return r.isEmpty ? null : r.first['value'] as String;
  }

  Future<void> setSetting(String key, String value) =>
      db.insert('settings', {'key': key, 'value': value}, conflictAlgorithm: ConflictAlgorithm.replace);

  // ---------- Catálogo ----------

  /// Con [byUse], primero los que más se anotan en los turnos.
  Future<List<ProductRow>> products({bool onlyActive = false, bool byUse = false}) async {
    final rows = await db.query('products',
        where: onlyActive ? 'active = 1' : null,
        orderBy: '${byUse ? '(SELECT COUNT(*) FROM movements m WHERE m.product_id = products.id) DESC, ' : ''}'
            'sort, name COLLATE NOCASE, id');
    return [
      for (final r in rows)
        ProductRow(r['id'] as int, r['name'] as String, Dec.parse(r['initial_price'] as String),
            r['active'] == 1, _dec(r['step']))
    ];
  }

  Future<int> addProduct(String name, Dec price, {Dec? step}) => db.insert('products',
      {'name': name.trim(), 'initial_price': price.toCanonical(), 'step': step?.toCanonical()});

  /// Renombrar no crea otro producto: la historia sigue con el mismo id.
  /// [step] fija lo que suma un toque al vender; [clearStep] vuelve a 1.
  Future<void> updateProduct(int id, {String? name, bool? active, Dec? step, bool clearStep = false}) => db.update(
      'products', {
        'name': ?name?.trim(),
        if (active != null) 'active': active ? 1 : 0,
        if (step != null || clearStep) 'step': step?.toCanonical(),
      },
      where: 'id = ?', whereArgs: [id]);

  /// Corrige el precio vigente desde que empezó ese tramo (D-11): cambia el
  /// último cambio de precio registrado o, si no hay, el precio inicial.
  /// Todo lo calculado con ese tramo (informes, inventario, caja) se recalcula.
  Future<void> correctPrice(int productId, Dec price) async {
    final r = await db.rawQuery('''
      SELECT m.id FROM movements m JOIN shifts s ON s.id = m.shift_id
      WHERE m.type = 'precio' AND m.product_id = ?
      ORDER BY s.date DESC, s.kind DESC, m.id DESC LIMIT 1''', [productId]);
    if (r.isEmpty) {
      await db.update('products', {'initial_price': price.toCanonical()}, where: 'id = ?', whereArgs: [productId]);
    } else {
      await db.update('movements', {'new_price': price.toCanonical()}, where: 'id = ?', whereArgs: [r.first['id']]);
    }
  }

  /// Borra el producto y todo lo suyo: movimientos, ventas, conteos y equivalencias.
  Future<void> deleteProduct(int id) async {
    await _autoBackup('antes de borrar un producto');
    await db.transaction((tx) async {
      await tx.delete('movements', where: 'product_id = ?', whereArgs: [id]);
      await tx.delete('sales', where: 'product_id = ?', whereArgs: [id]);
      await tx.delete('counts', where: 'product_id = ?', whereArgs: [id]);
      await tx.delete('aliases', where: "kind = 'producto' AND target = ?", whereArgs: ['$id']);
      await tx.delete('products', where: 'id = ?', whereArgs: [id]);
    });
  }

  /// Precio vigente ahora: último cambio registrado o precio inicial.
  Future<Dec> currentPrice(int productId) async {
    final r = await db.rawQuery('''
      SELECT m.new_price FROM movements m
      JOIN shifts s ON s.id = m.shift_id
      WHERE m.type = 'precio' AND m.product_id = ?
      ORDER BY s.date DESC, s.kind DESC, m.id DESC LIMIT 1''', [productId]);
    if (r.isNotEmpty) return Dec.parse(r.first['new_price'] as String);
    final p = await db.query('products', where: 'id = ?', whereArgs: [productId]);
    return Dec.parse(p.first['initial_price'] as String);
  }

  // ---------- Ciclos ----------

  Future<List<CycleRow>> cycles() async {
    final rows = await db.query('cycles', orderBy: 'start_date DESC, id DESC');
    return [for (final r in rows) _cycleRow(r)];
  }

  CycleRow _cycleRow(Map<String, Object?> r) => CycleRow(r['id'] as int,
      parseDate(r['start_date'] as String), r['days'] as int, r['status'] as String, r['previous_id'] as int?);

  /// Ciclo nuevo con sus turnos. Si hay un ciclo anterior, debe estar cerrado
  /// y su conteo final confirmado pasa a ser el inventario inicial (6.1).
  Future<int> createCycle(CommercialDate start, {int days = 3}) => db.transaction((tx) async {
        final prev = await tx.query('cycles', orderBy: 'start_date DESC, id DESC', limit: 1);
        int? prevId;
        if (prev.isNotEmpty) {
          final p = _cycleRow(prev.first);
          if (!p.closed) throw StateError('Cierra el ciclo anterior antes de abrir otro.');
          if (start.compareTo(p.end) <= 0) {
            throw StateError('El ciclo nuevo debe empezar después del ${p.end.ddmmyyyy}.');
          }
          prevId = p.id;
        }
        final id = await tx.insert('cycles',
            {'start_date': dateKey(start), 'days': days, 'previous_id': prevId});
        for (var i = 0; i < days; i++) {
          for (final k in ShiftKind.values) {
            await tx.insert('shifts', {'cycle_id': id, 'date': dateKey(addDays(start, i)), 'kind': k.index});
          }
        }
        // El inicial no se copia: es el final del anterior, enlazado (D-11).
        return id;
      });

  /// Borra el ciclo. Si otro parte de él, ese conserva su inicial como copia propia.
  Future<void> deleteCycle(int id) async {
    await _autoBackup('antes de borrar un ciclo');
    await db.transaction((tx) async {
      final next = await tx.query('cycles', where: 'previous_id = ?', whereArgs: [id]);
      for (final n in next) {
        await tx.execute('''INSERT OR REPLACE INTO counts(cycle_id, product_id, kind, qty, estante, exhibicion, venta, frio)
            SELECT ?, product_id, 'inicial', qty, estante, exhibicion, venta, frio FROM counts
            WHERE cycle_id = ? AND kind = 'final' ''', [n['id'], id]);
        await tx.update('cycles', {'previous_id': null}, where: 'id = ?', whereArgs: [n['id']]);
      }
      await tx.delete('cycles', where: 'id = ?', whereArgs: [id]);
    });
  }

  /// Dónde vive un conteo: el inicial de un ciclo con anterior es el final
  /// de ese anterior (el mismo dato, D-11).
  Future<(int, String)> _countSlot(int cycleId, String kind, [DatabaseExecutor? tx]) async {
    if (kind != 'inicial') return (cycleId, kind);
    final c = await (tx ?? db).query('cycles', columns: ['previous_id'], where: 'id = ?', whereArgs: [cycleId]);
    final prev = c.first['previous_id'] as int?;
    return prev == null ? (cycleId, kind) : (prev, 'final');
  }

  Future<CycleView> loadCycle(int id) async {
    final row = _cycleRow((await db.query('cycles', where: 'id = ?', whereArgs: [id])).first);
    final prods = await products();
    final names = {for (final p in prods) p.id: p.name};

    // Precio al abrir: último cambio en turnos anteriores a este ciclo.
    final before = await db.rawQuery('''
      SELECT m.product_id, m.new_price FROM movements m JOIN shifts s ON s.id = m.shift_id
      WHERE m.type = 'precio' AND s.date < ? ORDER BY s.date, s.kind, m.id''', [dateKey(row.start)]);
    final startPrice = {for (final r in before) r['product_id'] as int: Dec.parse(r['new_price'] as String)};
    final catalog = [
      for (final p in prods) Product('${p.id}', p.name, startPrice[p.id] ?? p.initialPrice, step: p.step)
    ];

    final shiftRows = await db.query('shifts', where: 'cycle_id = ?', whereArgs: [id], orderBy: 'date, kind');
    final moves = await db.rawQuery(
        'SELECT m.* FROM movements m JOIN shifts s ON s.id = m.shift_id WHERE s.cycle_id = ? ORDER BY m.id', [id]);
    final expenses = await db.rawQuery(
        'SELECT e.* FROM expenses e JOIN shifts s ON s.id = e.shift_id WHERE s.cycle_id = ? ORDER BY e.id', [id]);
    final notes = await db.rawQuery(
        'SELECT n.* FROM notes n JOIN shifts s ON s.id = n.shift_id WHERE s.cycle_id = ? ORDER BY n.id', [id]);
    final figures = await db.rawQuery(
        'SELECT f.* FROM reported_figures f JOIN shifts s ON s.id = f.shift_id WHERE s.cycle_id = ? ORDER BY f.id', [id]);
    final sales = await db.rawQuery(
        'SELECT v.* FROM sales v JOIN shifts s ON s.id = v.shift_id WHERE s.cycle_id = ? ORDER BY v.id', [id]);

    final views = <ShiftView>[];
    for (final s in shiftRows) {
      final sid = s['id'] as int;
      final ins = <StockIn>[], outs = <StockOut>[], reinv = <Reinvestment>[], prices = <PriceChange>[];
      final lines = <Line>[];
      for (final m in moves.where((m) => m['shift_id'] == sid)) {
        // Orden par para movimientos e impar para ventas (after_move * 2 + 1).
        final mid = m['id'] as int, ord = mid * 2, pid = '${m['product_id']}', name = names[m['product_id']];
        final qty = _dec(m['qty']);
        switch (m['type']) {
          case 'entrada':
            ins.add(StockIn('$mid', pid, qty!, order: ord));
            lines.add(Line('movements', mid, 'entrada', '${qty.format()} $name'));
          case 'baja':
            outs.add(StockOut(pid, qty!, order: ord));
            lines.add(Line('movements', mid, 'baja', '${qty.format()} $name'));
          case 'reinversion':
            final cov = m['covered_by'] as int?;
            final amount = _dec(m['amount'])!;
            reinv.add(Reinvestment(pid, qty!, amount, coveredByEntryId: cov?.toString(), order: ord));
            // Mercancía que entró: también figura en Entradas (D-13).
            if (cov == null) lines.add(Line('movements', mid, 'entrada', '${qty.format()} $name', mirror: true));
            lines.add(Line('movements', mid, 'reinversion',
                '${amount.money()} en ${qty.format()} $name${cov != null ? ' (incluida en una entrada)' : ''}',
                label: '${qty.format()} $name', value: amount.money()));
          case 'precio':
            final o = _dec(m['old_price'])!, n = _dec(m['new_price'])!;
            prices.add(PriceChange(pid, o, n,
                order: ord,
                countSnapshot: qty,
                snapshotMeaning: m['snapshot_confirmed'] == 1 ? SnapshotMeaning.confirmed : SnapshotMeaning.unconfirmed));
            lines.add(Line('movements', mid, 'precio',
                '$name: de ${o.money()} a ${n.money()}${qty != null ? ' (había ${qty.format()})' : ''}',
                label: name, value: '${o.money()} a ${n.money()}'));
        }
      }
      final exps = <Expense>[];
      for (final e in expenses.where((e) => e['shift_id'] == sid)) {
        final a = Dec.parse(e['amount'] as String);
        exps.add(Expense(e['concept'] as String, a));
        lines.add(Line('expenses', e['id'] as int, 'gasto', '${e['concept']}: ${a.money()}',
            label: e['concept'] as String, value: a.money()));
      }
      final raws = <RawField>[];
      for (final n in notes.where((n) => n['shift_id'] == sid)) {
        raws.add(RawField(n['label'] as String, n['value'] as String, concept: n['concept'] as String?));
        lines.add(Line('notes', n['id'] as int, 'nota',
            '${n['concept'] ?? n['label']}: ${n['value']}${n['concept'] == null ? ' (sin clasificar)' : ''}',
            label: '${n['concept'] ?? n['label']}', value: '${n['value']}'));
      }
      final reported = <ReportedFigure>[];
      for (final f in figures.where((f) => f['shift_id'] == sid)) {
        final v = Dec.parse(f['value'] as String);
        reported.add(ReportedFigure(
            f['concept'] as String, FigureScope.values.byName(f['scope'] as String), v));
        lines.add(Line('reported_figures', f['id'] as int, 'cifra',
            '${_conceptLabel[f['concept']]} ${_scopeLabel[f['scope']]}: ${v.money()}',
            label: '${_conceptLabel[f['concept']]} ${_scopeLabel[f['scope']]}', value: v.money()));
      }
      final shift = Shift(parseDate(s['date'] as String), ShiftKind.values[s['kind'] as int],
          worker: s['worker'] as String?,
          cash: _dec(s['cash']),
          noActivity: s['no_activity'] == 1,
          entries: ins,
          losses: outs,
          expenses: exps,
          reinvestments: reinv,
          priceChanges: prices,
          unclassified: raws,
          reported: reported,
          sales: [
            for (final v in sales.where((v) => v['shift_id'] == sid))
              Sale('${v['product_id']}', Dec.parse(v['qty'] as String), order: (v['after_move'] as int) * 2 + 1)
          ]);
      views.add(ShiftView(sid, shift, lines));
    }

    // Vacío = 0 (D-11): un conteo empezado pone a 0 lo que no se escribió.
    final zoneCounts = <String, Map<String, List<Dec?>>>{};
    Future<Map<String, Dec>> countsOf(String kind) async {
      final (cid, k) = await _countSlot(id, kind);
      final rows = await db.query('counts', where: 'cycle_id = ? AND kind = ?', whereArgs: [cid, k]);
      if (rows.isEmpty) return {};
      final out = {for (final p in prods) '${p.id}': Dec.zero};
      final z = zoneCounts[kind] = {};
      for (final c in rows) {
        out['${c['product_id']}'] = Dec.parse(c['qty'] as String);
        z['${c['product_id']}'] = _zonesOf(c);
      }
      return out;
    }

    final cycle = Cycle([for (var i = 0; i < row.days; i++) addDays(row.start, i)], [for (final v in views) v.shift],
        openingCount: await countsOf('inicial'), finalCount: await countsOf('final'));
    return CycleView(row, cycle, views, catalog, zoneCounts);
  }

  // ---------- Turnos ----------

  /// Todo se puede editar, también un ciclo cerrado (D-11).
  Future<void> _assertEditable(int shiftId) async {}

  /// Suma [delta] a la venta anotada del producto en el turno; a 0 o menos se borra.
  /// En una transacción: dos toques seguidos no se pisan.
  Future<void> addSale(int shiftId, int productId, Dec delta) => db.transaction((tx) async {
        final r = await tx.query('sales', where: 'shift_id = ? AND product_id = ?', whereArgs: [shiftId, productId]);
        final now = (r.isEmpty ? Dec.zero : Dec.parse(r.first['qty'] as String)) + delta;
        await setSale(shiftId, productId, now, tx);
      });

  /// Cuántos turnos ha tenido ventas anotadas cada producto: ordena la cuadrícula.
  Future<Map<String, int>> saleRank() async {
    final r = await db.rawQuery('SELECT product_id, COUNT(*) AS n FROM sales GROUP BY product_id');
    return {for (final x in r) '${x['product_id']}': x['n'] as int};
  }

  /// Fija la venta anotada del producto en el turno (0 la borra).
  Future<void> setSale(int shiftId, int productId, Dec qty, [DatabaseExecutor? tx]) async {
    final x = tx ?? db;
    if (qty.isZero || qty.isNegative) {
      await x.delete('sales', where: 'shift_id = ? AND product_id = ?', whereArgs: [shiftId, productId]);
      return;
    }
    final n = await x.update('sales', {'qty': qty.toCanonical()},
        where: 'shift_id = ? AND product_id = ?', whereArgs: [shiftId, productId]);
    if (n == 0) {
      final last = await x.rawQuery('SELECT COALESCE(MAX(id), 0) AS m FROM movements');
      await x.insert('sales',
          {'shift_id': shiftId, 'product_id': productId, 'qty': qty.toCanonical(), 'after_move': last.first['m']});
    }
  }

  Future<void> updateShift(int shiftId, {Dec? cash, bool clearCash = false, String? worker, bool? noActivity}) async {
    await _assertEditable(shiftId);
    await db.update(
        'shifts',
        {
          if (cash != null || clearCash) 'cash': cash?.toCanonical(),
          'worker': ?worker,
          if (noActivity != null) 'no_activity': noActivity ? 1 : 0,
        },
        where: 'id = ?',
        whereArgs: [shiftId]);
  }

  Future<int> _move(int shiftId, Map<String, Object?> v) async {
    await _assertEditable(shiftId);
    return db.insert('movements', {'shift_id': shiftId, ...v});
  }

  Future<int> addEntry(int shiftId, int productId, Dec qty) =>
      _move(shiftId, {'type': 'entrada', 'product_id': productId, 'qty': qty.toCanonical()});

  Future<int> addLoss(int shiftId, int productId, Dec qty) =>
      _move(shiftId, {'type': 'baja', 'product_id': productId, 'qty': qty.toCanonical()});

  /// [coveredByEntryId]: entrada que ya incluye esta mercancía (6.4).
  Future<int> addReinvestment(int shiftId, int productId, Dec qty, Dec amount, {int? coveredByEntryId}) =>
      _move(shiftId, {
        'type': 'reinversion',
        'product_id': productId,
        'qty': qty.toCanonical(),
        'amount': amount.toCanonical(),
        'covered_by': coveredByEntryId,
      });

  /// Cambio global de precio. [countAtChange]: lo que había en ese instante (opcional).
  Future<int> addPriceChange(int shiftId, int productId, Dec oldPrice, Dec newPrice, {Dec? countAtChange}) =>
      _move(shiftId, {
        'type': 'precio',
        'product_id': productId,
        'old_price': oldPrice.toCanonical(),
        'new_price': newPrice.toCanonical(),
        'qty': countAtChange?.toCanonical(),
      });

  Future<int> addExpense(int shiftId, String concept, Dec amount) async {
    await _assertEditable(shiftId);
    return db.insert('expenses', {'shift_id': shiftId, 'concept': concept.trim(), 'amount': amount.toCanonical()});
  }

  Future<int> addNote(int shiftId, String label, String value, {String? concept}) async {
    await _assertEditable(shiftId);
    return db.insert('notes', {'shift_id': shiftId, 'label': label.trim(), 'value': value.trim(), 'concept': concept});
  }

  Future<void> deleteLine(Line l) async {
    final r = await db.query(l.table, columns: ['shift_id'], where: 'id = ?', whereArgs: [l.id]);
    if (r.isEmpty) return;
    await _assertEditable(r.first['shift_id'] as int);
    await db.delete(l.table, where: 'id = ?', whereArgs: [l.id]);
  }

  /// Fila guardada de una línea, para editarla.
  Future<Map<String, Object?>> lineRow(Line l) async =>
      (await db.query(l.table, where: 'id = ?', whereArgs: [l.id])).first;

  /// Corrige campos de una línea (cantidad, importe, concepto, precio...).
  Future<void> updateLine(Line l, Map<String, Object?> values) async {
    await db.update(l.table, values, where: 'id = ?', whereArgs: [l.id]);
  }

  /// Entradas del turno a las que se puede vincular una reinversión.
  Future<List<(int, String)>> entriesOf(int shiftId, int productId) async {
    final r = await db.query('movements',
        where: "shift_id = ? AND product_id = ? AND type = 'entrada'", whereArgs: [shiftId, productId]);
    return [for (final m in r) (m['id'] as int, Dec.parse(m['qty'] as String).format())];
  }

  // ---------- Conteos ----------

  /// [qty] null borra el conteo. El inicial de un ciclo con anterior se
  /// guarda como final de ese anterior: son el mismo dato (D-11).
  Future<void> setCount(int cycleId, int productId, String kind, Dec? qty) async {
    final (cid, k) = await _countSlot(cycleId, kind);
    if (qty == null) {
      await db.delete('counts', where: 'cycle_id = ? AND product_id = ? AND kind = ?', whereArgs: [cid, productId, k]);
    } else {
      await db.insert('counts', {'cycle_id': cid, 'product_id': productId, 'kind': k, 'qty': qty.toCanonical()},
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  /// Zonas de un conteo; un total importado sin zonas se lee como Estante.
  static List<Dec?> _zonesOf(Map<String, Object?> c) => zones.any((z) => c[z] != null)
      ? [for (final z in zones) _dec(c[z])]
      : [_dec(c['qty']), for (final _ in zones.skip(1)) null];

  /// Guarda una sola celda y recalcula el total (la suma; vacía = 0) en la
  /// misma transacción: nunca pisa las otras zonas. Con todas las celdas
  /// vacías, el producto queda sin conteo.
  Future<void> setZone(int cycleId, int productId, String kind, int zone, Dec? value) => db.transaction((tx) async {
        final (cid, k) = await _countSlot(cycleId, kind, tx);
        const where = 'cycle_id = ? AND product_id = ? AND kind = ?';
        final r = await tx.query('counts', where: where, whereArgs: [cid, productId, k]);
        final vs = r.isEmpty ? <Dec?>[for (final _ in zones) null] : _zonesOf(r.first);
        vs[zone] = value;
        if (vs.every((v) => v == null)) {
          await tx.delete('counts', where: where, whereArgs: [cid, productId, k]);
          return;
        }
        await tx.insert(
            'counts',
            {
              'cycle_id': cid,
              'product_id': productId,
              'kind': k,
              'qty': vs.fold<Dec>(Dec.zero, (a, b) => a + (b ?? Dec.zero)).toCanonical(),
              for (var i = 0; i < zones.length; i++) zones[i]: vs[i]?.toCanonical(),
            },
            conflictAlgorithm: ConflictAlgorithm.replace);
      });

  // ---------- Cierre ----------

  /// Lo que falta para cerrar: turnos sin efectivo ni "sin actividad" y
  /// productos activos sin conteo final.
  Future<List<Missing>> missingToClose(CycleView v) async {
    final out = <Missing>[];
    for (final s in v.cycle.shifts) {
      if (!s.isRecorded) out.add(Missing('${s.date.ddmmyyyy} ${s.kind.label}: falta el efectivo'));
    }
    if (v.cycle.finalCount.isEmpty) out.add(const Missing('Falta el inventario final'));
    return out;
  }

  /// Cierra y guarda una revisión nueva del informe. Devuelve el informe.
  Future<String> closeCycle(int id) async {
    final v = await loadCycle(id);
    await _autoBackup('antes de cerrar ${v.row.start.ddmmyyyy}');
    final text = v.reports.cycleClose(v.cycle);
    await db.transaction((tx) async {
      await tx.update('cycles', {'status': 'cerrado'}, where: 'id = ?', whereArgs: [id]);
      await tx.insert('report_revisions',
          {'cycle_id': id, 'created_at': DateTime.now().toIso8601String(), 'text': text});
    });
    return text;
  }

  Future<void> reopenCycle(int id, [String reason = '']) async {
    await _autoBackup('antes de reabrir');
    await db.update('cycles', {'status': 'reabierto', 'reopen_reason': reason.trim().isEmpty ? null : reason.trim()},
        where: 'id = ?', whereArgs: [id]);
  }

  /// Importa conteos ya revisados en una sola transacción: crea los
  /// productos nuevos ([productId] null) y fija el conteo [kind] del ciclo.
  /// [cycleId] null o [qty] null: solo catálogo (crea los productos nuevos).
  Future<void> importCounts(int? cycleId, String kind, List<({int? productId, String name, Dec price, Dec? qty})> lines) async {
    final slot = cycleId == null ? null : await _countSlot(cycleId, kind);
    final ids = <int>{};
    for (final l in lines) {
      if (l.productId != null && !ids.add(l.productId!)) throw StateError('Producto repetido: ${l.name}');
    }
    await _autoBackup('antes de importar');
    await db.transaction((tx) async {
      for (final l in lines) {
        final id = l.productId ??
            await tx.insert('products', {'name': l.name.trim(), 'initial_price': l.price.toCanonical()});
        if (slot == null || l.qty == null) continue;
        await tx.insert('counts', {'cycle_id': slot.$1, 'product_id': id, 'kind': slot.$2, 'qty': l.qty!.toCanonical()},
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }

  // ---------- Importación de mensajes ----------

  /// Equivalencias aplicables: las globales y, si se conoce el remitente,
  /// las suyas, que prevalecen sobre las globales.
  /// Equivalencias aplicables. Prevalece formato sobre persona y persona sobre global.
  Future<Lexicon> lexicon({String? person, String? format}) async {
    final p = normalizeKey(person ?? ''), f = format ?? '';
    final rows = await db.query('aliases',
        where: "(person = '' AND format = '') OR (person = ? AND format = '') OR (person = '' AND format = ?)",
        whereArgs: [p, f],
        orderBy: "format <> '', person <> ''"); // las de más prioridad, al final: sobrescriben
    final products = <String, String>{}, concepts = <String, String>{}, origin = <String, String>{};
    for (final r in rows) {
      final kind = r['kind'] as String, norm = r['text_norm'] as String;
      (kind == 'producto' ? products : concepts)[norm] = r['target'] as String;
      origin['$kind:$norm'] = aliasScopeLabel(r['person'] as String, r['format'] as String);
    }
    return Lexicon(products: products, concepts: concepts, origin: origin);
  }

  /// Regla ya guardada para ese texto en ese mismo ámbito, si la hay.
  Future<String?> aliasTarget(String kind, String original, {String person = '', String format = ''}) async {
    final r = await db.query('aliases',
        columns: ['target'],
        where: 'kind = ? AND text_norm = ? AND person = ? AND format = ?',
        whereArgs: [kind, normalizeKey(original), normalizeKey(person), format]);
    return r.isEmpty ? null : r.first['target'] as String;
  }

  /// Guarda una equivalencia confirmada. [person] y [format] vacíos: para todo el negocio.
  Future<void> learnAlias(String kind, String original, String target, {String person = '', String format = ''}) =>
      db.insert(
          'aliases',
          {
            'kind': kind,
            'text_norm': normalizeKey(original),
            'original': original.trim(),
            'target': target,
            'created_at': DateTime.now().toIso8601String(),
            'person': normalizeKey(person),
            'format': format,
          },
          conflictAlgorithm: ConflictAlgorithm.replace);

  Future<List<AliasRow>> aliases() async {
    final rows = await db.query('aliases', orderBy: 'kind, text_norm, person');
    return [
      for (final r in rows)
        AliasRow(r['id'] as int, r['kind'] as String, r['original'] as String, r['target'] as String,
            r['person'] as String, r['format'] as String)
    ];
  }

  Future<void> deleteAlias(int id) => db.delete('aliases', where: 'id = ?', whereArgs: [id]);

  /// Fecha de una importación anterior del mismo texto, si la hubo.
  Future<DateTime?> alreadyImported(String source) async {
    final r = await db.query('import_batches',
        columns: ['created_at'], where: 'source_hash = ?', whereArgs: [sourceHash(source)], limit: 1);
    return r.isEmpty ? null : DateTime.parse(r.first['created_at'] as String);
  }

  /// Guarda en una transacción lo aceptado del mensaje, con vínculo a su
  /// lote y línea de origen. Los cambios de precio van antes que las
  /// entradas del mismo mensaje.
  Future<int> importMessage(int shiftId, MessageDraft md) async {
    await _assertEditable(shiftId);
    if (md.blocking.isNotEmpty) throw StateError('Quedan ${md.blocking.length} dudas por resolver.');
    final inc = md.items.where((d) => d.include).toList();
    if (inc.isEmpty) throw StateError('No hay nada marcado para importar.');
    await _autoBackup('antes de importar mensaje');
    return db.transaction((tx) async {
      final shift = (await tx.query('shifts', where: 'id = ?', whereArgs: [shiftId])).first;
      final cash = inc.where((d) => d.kind == DraftKind.efectivo).lastOrNull;
      final worker = inc.where((d) => d.kind == DraftKind.trabajador).lastOrNull;
      final bid = await tx.insert('import_batches', {
        'created_at': DateTime.now().toIso8601String(),
        'source_hash': sourceHash(md.source),
        'source_text': md.source,
        'sender': md.sender,
        'received_at': md.received?.toIso8601String(),
        'shift_id': shiftId,
        'interpreter_version': interpreterVersion,
        'prev_cash': shift['cash'],
        'cash_set': cash != null ? 1 : 0,
        'prev_worker': shift['worker'],
        'worker_set': worker != null ? 1 : 0,
      });
      await tx.update(
          'shifts',
          {
            'no_activity': 0,
            if (cash != null) 'cash': cash.amount!.toCanonical(),
            if (worker != null) 'worker': worker.text,
          },
          where: 'id = ?',
          whereArgs: [shiftId]);
      final src = {'batch_id': bid};
      final entryIds = <Draft, int>{};
      Future<int> move(Draft d, Map<String, Object?> v) =>
          tx.insert('movements', {'shift_id': shiftId, 'product_id': int.parse(d.productId!), 'source_line': d.line, ...src, ...v});
      for (final d in inc.where((d) => d.kind == DraftKind.precio)) {
        await move(d, {
          'type': 'precio',
          'old_price': d.oldPrice!.toCanonical(),
          'new_price': d.newPrice!.toCanonical(),
          'qty': d.count?.toCanonical(),
        });
      }
      for (final d in inc) {
        switch (d.kind) {
          case DraftKind.entrada:
            entryIds[d] = await move(d, {'type': 'entrada', 'qty': d.qty!.toCanonical()});
          case DraftKind.baja:
            await move(d, {'type': 'baja', 'qty': d.qty!.toCanonical()});
          case DraftKind.reinversion when d.coveredBy == null:
            await move(d, {'type': 'reinversion', 'qty': d.qty!.toCanonical(), 'amount': d.amount!.toCanonical()});
          case DraftKind.gasto:
            await tx.insert('expenses', {
              'shift_id': shiftId,
              'concept': d.label!,
              'amount': d.amount!.toCanonical(),
              'source_line': d.line,
              ...src
            });
          case DraftKind.nota:
            await tx.insert('notes', {
              'shift_id': shiftId,
              'label': d.label ?? d.raw,
              'value': d.text ?? d.amount?.format() ?? '',
              'concept': d.concept,
              'source_line': d.line,
              ...src
            });
          case DraftKind.reportado:
            await tx.insert('reported_figures', {
              'shift_id': shiftId,
              'concept': d.reportedConcept,
              'scope': d.scope!.name,
              'value': d.amount!.toCanonical(),
              'source_line': d.line,
              ...src
            });
          default:
        }
      }
      // Reinversiones incluidas en una entrada: después, para poder enlazarlas.
      for (final d in inc.where((d) => d.kind == DraftKind.reinversion && d.coveredBy != null)) {
        final covered = entryIds[d.coveredBy];
        if (covered == null) throw StateError('La entrada vinculada a la línea ${d.line} no se importa.');
        await move(d, {
          'type': 'reinversion',
          'qty': d.qty!.toCanonical(),
          'amount': d.amount!.toCanonical(),
          'covered_by': covered,
        });
      }
      return bid;
    });
  }

  Future<List<ImportBatchRow>> imports(int cycleId) async {
    final rows = await db.rawQuery('''
      SELECT b.*, s.date, s.kind,
        (SELECT COUNT(*) FROM movements m WHERE m.batch_id = b.id) +
        (SELECT COUNT(*) FROM expenses e WHERE e.batch_id = b.id) +
        (SELECT COUNT(*) FROM notes n WHERE n.batch_id = b.id) +
        (SELECT COUNT(*) FROM reported_figures f WHERE f.batch_id = b.id) AS records
      FROM import_batches b JOIN shifts s ON s.id = b.shift_id
      WHERE s.cycle_id = ? ORDER BY b.id DESC''', [cycleId]);
    return [
      for (final r in rows)
        ImportBatchRow(
          r['id'] as int,
          r['shift_id'] as int,
          (r['records'] as int) + (r['cash_set'] as int) + (r['worker_set'] as int),
          DateTime.parse(r['created_at'] as String),
          r['received_at'] == null ? null : DateTime.parse(r['received_at'] as String),
          r['sender'] as String?,
          r['source_text'] as String,
          Shift(parseDate(r['date'] as String), ShiftKind.values[r['kind'] as int]),
        )
    ];
  }

  /// Deshace una importación: borra lo que creó y devuelve efectivo y
  /// trabajador a su valor anterior.
  Future<void> undoImport(int batchId) async {
    final b = (await db.query('import_batches', where: 'id = ?', whereArgs: [batchId])).first;
    final shiftId = b['shift_id'] as int;
    await _assertEditable(shiftId);
    await db.transaction((tx) async {
      final restore = {
        if (b['cash_set'] == 1) 'cash': b['prev_cash'],
        if (b['worker_set'] == 1) 'worker': b['prev_worker'],
      };
      if (restore.isNotEmpty) await tx.update('shifts', restore, where: 'id = ?', whereArgs: [shiftId]);
      await tx.delete('import_batches', where: 'id = ?', whereArgs: [batchId]);
    });
  }

  Future<List<(String, String)>> reportRevisions(int cycleId) async {
    final r = await db.query('report_revisions', where: 'cycle_id = ?', whereArgs: [cycleId], orderBy: 'id DESC');
    return [for (final x in r) (x['created_at'] as String, x['text'] as String)];
  }
}

String aliasScopeLabel(String person, String format) => format.isNotEmpty
    ? 'del formato «$format»'
    : person.isNotEmpty
        ? 'de $person'
        : 'para todos';
