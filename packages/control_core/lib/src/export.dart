import 'dart:convert';

import 'dec.dart';
import 'engine.dart';
import 'model.dart';
import 'report.dart';

/// Versión del formato de exportación JSON. Subirla si cambia la forma.
const exportFormatVersion = 1;

String _date(CommercialDate d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Ciclo completo en JSON: decimales en forma canónica (texto) e ids
/// estables, para poder reimportarlo sin perder identidad ni decimales.
String cycleToJson(Cycle c, List<Product> products, {required String status, DateTime? at}) {
  String? dec(Dec? d) => d?.toCanonical();
  Map<String, String> counts(Map<String, Dec> m) => {for (final e in m.entries) e.key: e.value.toCanonical()};
  return const JsonEncoder.withIndent('  ').convert({
    'format': 'control_comercial.cycle',
    'version': exportFormatVersion,
    'exportedAt': (at ?? DateTime.now()).toIso8601String(),
    'status': status,
    'days': [for (final d in c.days) _date(d)],
    'products': [
      for (final p in products)
        {'id': p.id, 'name': p.name, 'priceAtStart': dec(p.initialPrice), 'priceAtClose': dec(Engine.closingPrice(p, c))}
    ],
    'openingCount': counts(c.openingCount),
    'finalCount': counts(c.finalCount),
    'shifts': [
      for (final s in c.shifts)
        {
          'date': _date(s.date),
          'kind': s.kind.name,
          'worker': s.worker,
          'cash': dec(s.cash),
          'noActivity': s.noActivity,
          'dineroVenta': dec(Engine.shift(s).dineroVenta),
          'entries': [for (final e in s.entries) {'id': e.id, 'product': e.productId, 'qty': dec(e.qty), 'order': e.order}],
          'losses': [for (final o in s.losses) {'product': o.productId, 'qty': dec(o.qty), 'order': o.order}],
          'expenses': [for (final e in s.expenses) {'concept': e.concept, 'amount': dec(e.amount)}],
          'reinvestments': [
            for (final r in s.reinvestments)
              {
                'product': r.productId,
                'qty': dec(r.qty),
                'amount': dec(r.amount),
                'coveredByEntry': r.coveredByEntryId,
                'order': r.order,
              }
          ],
          'priceChanges': [
            for (final p in s.priceChanges)
              {
                'product': p.productId,
                'old': dec(p.oldPrice),
                'new': dec(p.newPrice),
                'countAtChange': dec(p.countSnapshot),
                'countConfirmed': p.snapshotMeaning == SnapshotMeaning.confirmed,
                'order': p.order,
              }
          ],
          'notes': [for (final n in s.unclassified) {'label': n.label, 'value': n.value, 'concept': n.concept}],
        }
    ],
  });
}

String _csvField(String s) => RegExp(r'[;"\n]').hasMatch(s) ? '"${s.replaceAll('"', '""')}"' : s;

/// Inventario final en CSV (separador ";", coma decimal, como en hojas de
/// cálculo en español). Sin conteo físico, la celda de cantidad queda vacía.
String finalInventoryCsv(Cycle c, List<Product> products) {
  final out = ['precio;producto;cantidad'];
  for (final p in products) {
    final q = c.finalCount[p.id];
    out.add('${Engine.closingPrice(p, c).format()};${_csvField(p.name)};${q?.format() ?? ''}');
  }
  return out.join('\n');
}

/// Línea de un texto "precio - producto - cantidad" (formato FINALES).
class ParsedCountLine {
  final int lineNo;
  final String raw;
  final Dec? price, qty;
  final String? name;
  const ParsedCountLine(this.lineNo, this.raw, {this.price, this.name, this.qty});

  /// Legible: precio y producto; la cantidad es opcional (solo catálogo).
  bool get ok => price != null && name != null;
}

final _countLine = RegExp(r'^\s*[-•]?\s*\$?\s*(-?[\d.,\s]*\d)\s+-\s+(.+?)\s+-\s+(-?[\d.,\s]*\d)\s*$');
// CSV propio: precio;producto;cantidad (producto quizá entre comillas).
final _csvLine = RegExp(r'^\s*\$?\s*(-?[\d.,\s]*\d)\s*;\s*("(?:[^"]|"")*"|[^;]*?)\s*;\s*(-?[\d.,\s]*\d)\s*$');
// Solo catálogo: «precio - producto» (D-11).
final _priceLine = RegExp(r'^\s*[-•]?\s*\$?\s*(\d[\d.,\s]*\d|\d)\s+-\s+(.+?)\s*$');

/// Interpreta cada línea no vacía. Las que no encajan se devuelven con
/// [ParsedCountLine.ok] falso: se muestran, nunca se descartan en silencio.
List<ParsedCountLine> parseCountText(String text) {
  final out = <ParsedCountLine>[];
  final lines = text.split(RegExp(r'\r?\n'));
  for (var i = 0; i < lines.length; i++) {
    final raw = lines[i];
    if (raw.trim().isEmpty || normalizeKey(raw) == 'precio;producto;cantidad') continue;
    final m = _countLine.firstMatch(raw) ?? _csvLine.firstMatch(raw) ?? _priceLine.firstMatch(raw);
    if (m == null) {
      out.add(ParsedCountLine(i + 1, raw));
      continue;
    }
    try {
      var name = m.group(2)!.trim();
      if (name.length > 1 && name.startsWith('"') && name.endsWith('"')) {
        name = name.substring(1, name.length - 1).replaceAll('""', '"');
      }
      out.add(ParsedCountLine(i + 1, raw, price: Dec.parse(m.group(1)!), name: name, qty: m.groupCount >= 3 && m.group(3) != null ? Dec.parse(m.group(3)!) : null));
    } on FormatException {
      out.add(ParsedCountLine(i + 1, raw));
    }
  }
  return out;
}

/// Coincidencia con el catálogo: mismo nombre normalizado y mismo precio.
/// Con nombre igual y precio distinto no se supone que sea el mismo producto.
String? matchProduct(ParsedCountLine l, Iterable<({String id, String name, Dec price})> catalog) {
  final k = normalizeKey(l.name!);
  final hits = catalog.where((p) => normalizeKey(p.name) == k && p.price == l.price).toList();
  return hits.length == 1 ? hits.single.id : null;
}

/// Estadísticas de un ciclo (17.2). Solo datos registrados y cálculos del
/// motor; ninguna venta ni unidad vendida estimada.
class CycleStats {
  final Map<String, Dec> expensesByConcept; // etiqueta → total
  final Map<String, ({Dec qty, Dec amount})> reinvestmentsByProduct;
  final Map<String, ({Dec qty, Dec value})> lossesByProduct; // valoradas al precio vigente en el momento
  final Map<String, Dec> unexplained; // producto → conteo final − saldo teórico (≠ 0)
  const CycleStats(this.expensesByConcept, this.reinvestmentsByProduct, this.lossesByProduct, this.unexplained);

  factory CycleStats.of(Cycle c, List<Product> products) {
    final byId = {for (final p in products) p.id: p};
    final exp = <String, Dec>{}, labels = <String, String>{};
    final reinv = <String, ({Dec qty, Dec amount})>{};
    final loss = <String, ({Dec qty, Dec value})>{};
    for (final s in c.shifts) {
      for (final e in s.expenses) {
        final k = normalizeKey(e.concept);
        labels.putIfAbsent(k, () => e.concept);
        exp[labels[k]!] = (exp[labels[k]!] ?? Dec.zero) + e.amount;
      }
      for (final r in s.reinvestments) {
        final o = reinv[r.productId];
        reinv[r.productId] = (qty: (o?.qty ?? Dec.zero) + r.qty, amount: (o?.amount ?? Dec.zero) + r.amount);
      }
      for (final l in s.losses) {
        final p = byId[l.productId];
        if (p == null) continue;
        final v = l.qty * Engine.priceAt(p, c.shifts, Instant(s.date, s.kind, l.order));
        final o = loss[l.productId];
        loss[l.productId] = (qty: (o?.qty ?? Dec.zero) + l.qty, value: (o?.value ?? Dec.zero) + v);
      }
    }
    final diff = <String, Dec>{};
    for (final p in products) {
      final th = Engine.theoreticalBalance(p.id, c.openingCount[p.id], c.shifts);
      final d = Engine.unexplainedDifference(c.finalCount[p.id], th);
      if (d != null && !d.isZero) diff[p.id] = d;
    }
    return CycleStats(exp, reinv, loss, diff);
  }
}
