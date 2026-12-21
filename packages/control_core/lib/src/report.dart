import 'dec.dart';
import 'engine.dart';
import 'model.dart';

String normalizeKey(String s) {
  const from = 'áéíóúüñÁÉÍÓÚÜÑ', to = 'aeiouunAEIOUUN';
  final b = StringBuffer();
  for (final ch in s.trim().split('')) {
    final i = from.indexOf(ch);
    b.write(i >= 0 ? to[i] : ch);
  }
  return b.toString().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
}

/// Suma por clave conservando el orden de primera aparición.
Map<String, Dec> _consolidate(Iterable<(String, Dec)> xs) {
  final m = <String, Dec>{};
  for (final (k, v) in xs) {
    m[k] = (m[k] ?? Dec.zero) + v;
  }
  return m;
}

/// Informes en texto plano, copiables. Consumen solo el [Engine].
class Reports {
  final Map<String, Product> catalog;
  Reports(Iterable<Product> products) : catalog = {for (final p in products) p.id: p};

  String _qtyLine(String productId, Dec q) => '${q.format()} ${catalog[productId]!.name}';

  String _range(List<CommercialDate> d) {
    final a = d.first, b = d.last;
    String two(int n) => n.toString().padLeft(2, '0');
    if (a.year == b.year && a.month == b.month) return '${two(a.day)}-${b.ddmmyyyy}';
    return '${a.ddmmyyyy}-${b.ddmmyyyy}';
  }

  String _moneyOr(Dec? v, DayTotals d) =>
      v?.money() ?? 'pendiente (falta ${d.missing.map((k) => k.label).join(' y ')})';

  /// Cierre de ciclo con el orden obligatorio de secciones (10.3).
  String cycleClose(Cycle c, {bool includeZeroFinals = true}) {
    final out = <String>[];
    final days = Engine.days(c);
    String dayLabel(int i) => 'Día ${i + 1} — ${c.days[i].ddmmyyyy}';
    Dec? total(Iterable<Dec?> xs) => xs.any((x) => x == null) ? null : xs.fold<Dec>(Dec.zero, (a, b) => a + b!);
    String tot(Dec? v) => v?.money() ?? 'pendiente (acumulado incompleto)';

    out.add('CIERRE DE CICLO — ${_range(c.days)}');

    out.add('DINERO RECOGIDO');
    for (var i = 0; i < days.length; i++) {
      out.add('- Día ${i + 1}: ${_moneyOr(days[i].cash, days[i])}');
    }
    out.add('TOTAL: ${tot(total(days.map((d) => d.cash)))}');

    out.add('DINERO DE VENTA TOTAL');
    for (var i = 0; i < days.length; i++) {
      out.add('- Día ${i + 1}: ${_moneyOr(days[i].dineroVenta, days[i])}');
    }
    out.add('TOTAL: ${tot(total(days.map((d) => d.dineroVenta)))}');

    for (final kind in ShiftKind.values) {
      out.add('DINERO ${kind.label.toUpperCase()}');
      final ts = [for (final d in days) kind == ShiftKind.matutino ? d.morning : d.night];
      for (var i = 0; i < ts.length; i++) {
        final t = ts[i];
        out.add('${dayLabel(i)}: Efectivo ${t?.cash?.money() ?? 'pendiente'}; '
            'Total ${t?.dineroVenta?.money() ?? 'pendiente'}');
      }
      out.add('TOTAL EFECTIVO: ${tot(total(ts.map((t) => t?.cash)))}');
      out.add('TOTAL: ${tot(total(ts.map((t) => t?.dineroVenta)))}');
    }

    out.add('GASTOS');
    final labels = <String, String>{};
    final gastos = _consolidate([
      for (final s in c.shifts)
        for (final e in s.expenses) (normalizeKey(e.concept), e.amount),
    ]);
    for (final s in c.shifts) {
      for (final e in s.expenses) {
        labels.putIfAbsent(normalizeKey(e.concept), () => e.concept);
      }
    }
    gastos.forEach((k, v) => out.add('- ${labels[k]}: ${v.money()}'));
    out.add('TOTAL: ${gastos.values.fold(Dec.zero, (a, b) => a + b).money()}');

    out.add('REINVERSIONES');
    var reinv = Dec.zero;
    for (final s in c.shifts) {
      for (final r in s.reinvestments) {
        out.add('- ${_qtyLine(r.productId, r.qty)}: ${r.amount.money()}');
        reinv += r.amount;
      }
    }
    out.add('TOTAL: ${reinv.money()}');

    out.add('CAMBIOS DE PRECIOS');
    for (var i = 0; i < c.days.length; i++) {
      for (final kind in ShiftKind.values) {
        final s = c.shift(c.days[i], kind);
        if (s == null || s.priceChanges.isEmpty) continue;
        out.add('${dayLabel(i)} (${kind.label})');
        for (final pc in [...s.priceChanges]..sort((a, b) => a.order.compareTo(b.order))) {
          out.add('- ${catalog[pc.productId]!.name}: de ${pc.oldPrice.money()} a ${pc.newPrice.money()}.');
        }
      }
    }

    out.add('ENTRADAS');
    for (var i = 0; i < c.days.length; i++) {
      final ins = _consolidate([
        for (final kind in ShiftKind.values)
          if (c.shift(c.days[i], kind) case final s?)
            for (final x in Engine.physicalIns(s)) (x.productId, x.qty),
      ]);
      if (ins.isEmpty) continue;
      out.add(dayLabel(i));
      ins.forEach((p, q) => out.add('- ${_qtyLine(p, q)}'));
    }

    out.add('BAJAS');
    final outs = _consolidate([
      for (final s in c.shifts)
        for (final o in s.losses) (o.productId, o.qty),
    ]);
    outs.forEach((p, q) => out.add('- ${_qtyLine(p, q)}'));

    out.add('FINALES');
    out.addAll(finalInventoryLines(c, includeZero: includeZeroFinals));
    return out.join('\n');
  }

  /// "precio - producto - cantidad" con precio vigente al cierre (10.4).
  /// Sin conteo físico confirmado la línea lo dice; no se usa saldo teórico.
  List<String> finalInventoryLines(Cycle c, {bool includeZero = true}) {
    final out = <String>[];
    for (final p in catalog.values) {
      final q = c.finalCount[p.id];
      if (q != null && q.isZero && !includeZero) continue;
      out.add('${Engine.closingPrice(p, c).format()} - ${p.name} - ${q?.format() ?? 'sin conteo físico'}');
    }
    return out;
  }

  /// Informe de turno (10.1); el nocturno añade acumulados diarios (10.2).
  /// Informe del turno con la fórmula del director (D-13): bloques
  /// separados por una línea en blanco, cifras sin «$» y con separador de
  /// miles solo desde 10 000. Las reinversiones no incluidas en una entrada
  /// figuran también en Entradas, porque es mercancía que entró.
  String shiftReport(Cycle c, Shift s) {
    String n(Dec d) => d.format(group: d.format().replaceAll('-', '').split(',').first.length >= 5);
    String item(String pid, Dec q) => '${q.format()} ${catalog[pid]?.name ?? pid}';
    final y = s.date.ddmmyyyy;
    final t = Engine.shift(s);
    final blocks = <List<String>>[
      [
        ['Entradas ${y.substring(0, 6)}${y.substring(8)} ${s.kind.label}', if (s.worker != null) s.worker!].join(' '),
        for (final x in Engine.physicalIns(s)) item(x.productId, x.qty),
      ],
      if (s.noActivity) ['Turno sin actividad'],
      if (s.expenses.isNotEmpty) ['Gastos', for (final e in s.expenses) '${n(e.amount)} ${e.concept}'],
      if (s.losses.isNotEmpty) ['Bajas', for (final o in s.losses) item(o.productId, o.qty)],
      if (s.reinvestments.isNotEmpty)
        ['Reinversión', for (final r in s.reinvestments) '${n(r.amount)} en ${item(r.productId, r.qty)}'],
      if (s.priceChanges.isNotEmpty)
        [
          'Cambio de precio',
          for (final pc in s.priceChanges) '${catalog[pc.productId]?.name ?? pc.productId}: ${n(pc.oldPrice)} a ${n(pc.newPrice)}',
        ],
      [
        'Efectivo: ${t.cash == null ? 'pendiente' : n(t.cash!)}',
        'Dinero de Venta: ${t.dineroVenta == null ? 'pendiente' : n(t.dineroVenta!)}',
        if (s.kind == ShiftKind.nocturno && Engine.day(c, s.date).complete) ...[
          'Dinero recogido del día: ${n(Engine.day(c, s.date).cash!)}',
          'Dinero de Venta del día: ${n(Engine.day(c, s.date).dineroVenta!)}',
        ],
      ],
      if (s.unclassified.any((u) => u.concept != null))
        ['Notas', for (final u in s.unclassified.where((u) => u.concept != null)) '${u.concept}: ${u.value}'],
      if (s.unclassified.any((u) => u.concept == null))
        ['Pendiente de clasificar', for (final u in s.unclassified.where((u) => u.concept == null)) '${u.label}: ${u.value}'],
    ];
    return blocks.map((b) => b.join('\n')).join('\n\n');
  }
}
