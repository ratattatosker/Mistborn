import 'package:control_core/control_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/repo.dart';
import 'common.dart';
import 'message_import_screen.dart';
import 'style.dart';

const _sections = {
  'entrada': 'Entradas',
  'baja': 'Bajas',
  'gasto': 'Gastos',
  'reinversion': 'Reinversiones',
  'precio': 'Cambios de precio',
  'nota': 'Notas',
  'cifra': 'Cifras declaradas',
};
const _icons = {
  'entrada': Icons.south_west,
  'baja': Icons.remove_circle_outline,
  'gasto': Icons.payments_outlined,
  'reinversion': Icons.shopping_cart_outlined,
  'precio': Icons.sell_outlined,
  'nota': Icons.sticky_note_2_outlined,
  'cifra': Icons.fact_check_outlined,
};

/// Turnos: caja del turno, ventas anotadas, olvidos posibles y movimientos.
class ShiftTab extends StatefulWidget {
  final Repo repo;
  final CycleView v;
  final int shiftId;
  final ValueChanged<int> onSelect;
  final Future<void> Function() reload;
  const ShiftTab(this.repo, this.v, this.shiftId, {super.key, required this.onSelect, required this.reload});
  @override
  State<ShiftTab> createState() => _ShiftTabState();
}

class _ShiftTabState extends State<ShiftTab> {
  String q = '';
  Map<String, int> rank = {};
  Repo get repo => widget.repo;
  CycleView get v => widget.v;
  ShiftView get sv => v.shifts.firstWhere((s) => s.id == widget.shiftId);
  int get id => widget.shiftId;

  @override
  void initState() {
    super.initState();
    repo.saleRank().then((r) {
      if (mounted) setState(() => rank = r);
    });
  }

  Future<void> _run(Future<void> Function() f) async {
    await guard(context, f);
    await widget.reload();
  }

  Product _product(String pid) => v.catalog[pid]!;

  /// Precio vigente ahora en este turno (tras sus cambios de precio).
  Dec _priceNow(Product p) => Engine.priceAt(p, v.cycle.shifts, Instant(sv.shift.date, sv.shift.kind, 1 << 40));

  @override
  Widget build(BuildContext context) {
    final s = sv.shift;
    final cash = ShiftCash.of(s, v.catalog, v.cycle.shifts);
    final diff = cash.difference;
    return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
      _selector(),
      _summary(s, cash),
      _sales(s, cash),
      if (diff != null && !diff.isZero) _forgotten(diff),
      _movements(),
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
        child: Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              icon: const Icon(Icons.move_to_inbox_outlined),
              label: const Text('Importar mensaje'),
              onPressed: () async {
                await Navigator.push(
                    context, MaterialPageRoute<void>(builder: (_) => MessageImportScreen(repo, v.row.id)));
                await widget.reload();
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FilledButton.icon(
              icon: const Icon(Icons.receipt_long_outlined),
              label: const Text('Informe del turno'),
              onPressed: () => _report(s),
            ),
          ),
        ]),
      ),
    ]);
  }

  // ---------- Selector de turno ----------

  /// Los 6 turnos a la vista: una columna por día, mañana y noche.
  Widget _selector() => Card(
        margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Row(children: [
            for (var day = 0; day < v.shifts.length ~/ 2; day++)
              Expanded(
                child: Column(children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text('Día ${day + 1} · ${v.shifts[day * 2].shift.date.ddmmyyyy.substring(0, 5)}',
                        style: const TextStyle(fontSize: 12, color: muted)),
                  ),
                  for (final sv in v.shifts.skip(day * 2).take(2)) _shiftButton(sv),
                ]),
              ),
          ]),
        ),
      );

  Widget _shiftButton(ShiftView sv) {
    final on = sv.id == id;
    return Padding(
      padding: const EdgeInsets.all(3),
      child: Material(
        color: on ? accent : Colors.transparent,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8), side: BorderSide(color: on ? accent : const Color(0xFFE2E5EA))),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => widget.onSelect(sv.id),
          child: SizedBox(
            height: 34,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              if (sv.shift.isRecorded)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Icon(Icons.check_circle, size: 14, color: on ? Colors.white : positive),
                ),
              Text(sv.shift.kind == ShiftKind.matutino ? 'Mañana' : 'Noche',
                  style: TextStyle(fontWeight: FontWeight.w600, color: on ? Colors.white : null)),
            ]),
          ),
        ),
      ),
    );
  }

  // ---------- Resumen ----------

  Widget _summary(Shift s, ShiftCash cash) {
    final t = Engine.shift(s), day = Engine.day(v.cycle, s.date);
    final diff = cash.difference;
    final dl = diff == null ? null : diffLabel(diff);
    return Panel(
      '${s.date.ddmmyyyy} · ${s.kind.label}',
      action: PopupMenuButton<String>(
        onSelected: (a) => switch (a) {
          'worker' => _editWorker(),
          'clear' => _run(() => repo.updateShift(id, clearCash: true)),
          _ => _run(() => repo.updateShift(id, noActivity: !s.noActivity)),
        },
        itemBuilder: (_) => [
          const PopupMenuItem(value: 'worker', child: Text('Trabajador')),
          PopupMenuItem(value: 'idle', child: Text(s.noActivity ? 'Quitar «sin actividad»' : 'Marcar sin actividad')),
          if (s.cash != null) const PopupMenuItem(value: 'clear', child: Text('Borrar efectivo')),
        ],
      ),
      children: [
        if (s.worker != null || s.noActivity)
          Text([if (s.worker != null) s.worker!, if (s.noActivity) 'Sin actividad'].join(' · '),
              style: const TextStyle(color: muted)),
        Row(children: [
          Expanded(child: Figure('Efectivo', t.cash?.money() ?? 'Anotar', big: true, onTap: _editCash, color: t.cash == null ? accent : null)),
          Expanded(child: Figure('Caja esperada', cash.hasSales ? cash.expected.money() : '—', big: true)),
        ]),
        Row(children: [
          Expanded(child: Figure('Diferencia', dl?.$1 ?? (cash.hasSales ? 'Falta efectivo' : 'Sin ventas anotadas'), color: dl?.$2)),
          Expanded(child: Figure('Dinero de Venta', t.dineroVenta?.money() ?? 'pendiente')),
        ]),
        const Divider(height: 20),
        KV('Gastos', t.expenses.money()),
        KV('Reinversiones', t.reinvestments.money()),
        if (cash.hasSales) KV('Ventas anotadas', cash.noted.money()),
        const SizedBox(height: 6),
        Text('Día ${s.date.ddmmyyyy}', style: const TextStyle(fontWeight: FontWeight.w600, color: accent)),
        KV('Dinero recogido del día', day.cash?.money() ?? 'falta ${day.missing.map((k) => k.label).join(' y ')}'),
        KV('Dinero de Venta del día', day.dineroVenta?.money() ?? 'incompleto', strong: true),
      ],
    );
  }

  Future<void> _editCash() async {
    final c = await askNumber(context, 'Efectivo del turno', initial: sv.shift.cash);
    if (c != null) await _run(() => repo.updateShift(id, cash: c));
  }

  Future<void> _editWorker() async {
    final w = await askText(context, 'Trabajador', initial: sv.shift.worker ?? '');
    if (w != null) await _run(() => repo.updateShift(id, worker: w));
  }

  // ---------- Ventas ----------

  Widget _sales(Shift s, ShiftCash cash) {
    final sold = {for (final x in s.sales) x.productId: x.qty};
    final k = normalizeKey(q);
    final list = v.products.where((p) => k.isEmpty || normalizeKey(p.name).contains(k)).toList()
      ..sort((a, b) {
        final r = (rank[b.id] ?? 0).compareTo(rank[a.id] ?? 0);
        return r != 0 ? r : a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
    return Panel(
      'Ventas anotadas',
      action: cash.hasSales
          ? Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(cash.noted.money(), style: const TextStyle(fontWeight: FontWeight.w700, fontFeatures: tabular)),
            )
          : null,
      children: [
        const Text('Toca para sumar; mantén pulsado para escribir la cantidad.', style: TextStyle(fontSize: 12, color: muted)),
        const SizedBox(height: 8),
        TextField(
          decoration: const InputDecoration(prefixIcon: Icon(Icons.search, size: 20), hintText: 'Buscar producto', border: OutlineInputBorder()),
          onChanged: (x) => setState(() => q = x),
        ),
        const SizedBox(height: 10),
        if (list.isEmpty) const Text('No hay productos: añádelos en el Catálogo.', style: TextStyle(color: muted)),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: list.length,
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 130, mainAxisExtent: 84, crossAxisSpacing: 8, mainAxisSpacing: 8),
          itemBuilder: (_, i) => _tile(list[i], sold[list[i].id]),
        ),
      ],
    );
  }

  Widget _tile(Product p, Dec? qty) {
    final on = qty != null;
    return Material(
      color: on ? accent.withValues(alpha: 0.08) : const Color(0xFFF8F9FB),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10), side: BorderSide(color: on ? accent : const Color(0xFFE2E5EA))),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => _run(() => repo.addSale(id, int.parse(p.id), p.unit)),
        onLongPress: () => _setQty(p, qty),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Text(p.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, height: 1.15)),
            ),
            Row(children: [
              Expanded(
                child: Text(_priceNow(p).money(), style: const TextStyle(fontSize: 11, color: muted, fontFeatures: tabular)),
              ),
              if (on)
                Text(qty.format(), style: const TextStyle(fontWeight: FontWeight.w800, color: accent, fontFeatures: tabular)),
            ]),
          ]),
        ),
      ),
    );
  }

  Future<void> _setQty(Product p, Dec? qty) async {
    final n = await askNumber(context, 'Vendido: ${p.name}',
        initial: qty, hint: p.unit == Dec.int(1) ? 'Cantidad (0 borra)' : 'Cantidad: ${p.unit.format()} = 1 suelto (0 borra)');
    if (n != null) await _run(() => repo.setSale(id, int.parse(p.id), n));
  }

  // ---------- Olvidos ----------

  Widget _forgotten(Dec diff) {
    if (diff.isNegative) {
      return Panel('Falta dinero', children: [
        Text('En caja hay ${(-diff).money()} menos de lo anotado. Revisa ventas anotadas de más, '
            'gastos o reinversiones sin anotar.'),
      ]);
    }
    final weight = {for (final p in v.products) p.id: (rank[p.id] ?? 0)};
    final sug = suggestForgotten(diff, [for (final p in v.products) (product: p, price: _priceNow(p))], weight: weight);
    return Panel('Posibles ventas sin anotar', children: [
      Text('Sobran ${diff.money()}. Combinaciones que dan justo esa cifra:'),
      const SizedBox(height: 4),
      if (sug.isEmpty) const Text('Ninguna combinación de hasta tres productos da justo esa cifra.', style: TextStyle(color: muted)),
      for (final x in sug)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(children: [
            Expanded(
              child: Text([for (final i in x.items) '${qtyLabel(i.qty, i.product.unit)} ${i.product.name}'].join(' + ')),
            ),
            TextButton(
              onPressed: () => _run(() async {
                for (final i in x.items) {
                  await repo.addSale(id, int.parse(i.product.id), i.qty);
                }
              }),
              child: const Text('Anotar'),
            ),
          ]),
        ),
    ]);
  }

  // ---------- Movimientos ----------

  Widget _movements() {
    final lines = sv.lines;
    return Panel(
      'Movimientos',
      action: PopupMenuButton<String>(
        tooltip: 'Añadir',
        icon: const Icon(Icons.add_circle, color: accent),
        onSelected: _add,
        itemBuilder: (_) => [
          for (final e in _sections.entries)
            if (e.key != 'cifra')
              PopupMenuItem(value: e.key, child: ListTile(leading: Icon(_icons[e.key]), title: Text(e.value), dense: true)),
        ],
      ),
      children: [
        if (lines.isEmpty) const Text('Sin movimientos. Añádelos con + o importa el mensaje del turno.', style: TextStyle(color: muted)),
        for (final e in _sections.entries)
          if (lines.where((l) => l.type == e.key).toList() case final ls when ls.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 2),
              child: Text(e.value, style: const TextStyle(fontWeight: FontWeight.w600, color: accent)),
            ),
            for (final l in ls)
              Dismissible(
                key: ValueKey('${l.table}${l.id}'),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 16),
                  color: negative.withValues(alpha: 0.12),
                  child: const Icon(Icons.delete_outline, color: negative),
                ),
                confirmDismiss: (_) => confirm(context, 'Borrar', l.text, ok: 'Borrar'),
                onDismissed: (_) => _run(() => repo.deleteLine(l)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(children: [
                    Icon(_icons[l.type], size: 18, color: muted),
                    const SizedBox(width: 10),
                    Expanded(child: Text(l.text)),
                  ]),
                ),
              ),
          ],
        if (lines.isNotEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text('Desliza a la izquierda para borrar.', style: TextStyle(fontSize: 11, color: muted)),
          ),
      ],
    );
  }

  Future<void> _add(String type) async {
    switch (type) {
      case 'gasto':
        final concept = await askText(context, 'Concepto del gasto', hint: 'Frank, Salario de María…');
        if (concept == null || concept.isEmpty || !mounted) return;
        final amount = await askNumber(context, 'Importe de «$concept»');
        if (amount != null) await _run(() => repo.addExpense(id, concept, amount));
      case 'nota':
        final label = await askText(context, 'Etiqueta', hint: 'Como aparece en el mensaje');
        if (label == null || label.isEmpty || !mounted) return;
        final value = await askText(context, 'Valor de «$label»');
        if (value != null && value.isNotEmpty) await _run(() => repo.addNote(id, label, value));
      default:
        final p = await pickProduct(context, repo);
        if (p == null || !mounted) return;
        switch (type) {
          case 'entrada':
            final q = await askNumber(context, 'Entrada: ${p.name}', hint: 'Cantidad');
            if (q != null) await _run(() => repo.addEntry(id, p.id, q));
          case 'baja':
            final q = await askNumber(context, 'Baja: ${p.name}', hint: 'Cantidad');
            if (q != null) await _run(() => repo.addLoss(id, p.id, q));
          case 'reinversion':
            await _addReinvestment(p);
          case 'precio':
            final old = _priceNow(_product('${p.id}'));
            final np = await askNumber(context, '${p.name}: precio nuevo', hint: 'Ahora ${old.money()}');
            if (np == null || !mounted) return;
            final count = await askNumber(context, 'Cantidad que había al cambiar (opcional)',
                hint: 'Sirve para cobrar cada parte a su precio');
            await _run(() => repo.addPriceChange(id, p.id, old, np, countAtChange: count));
        }
    }
  }

  /// Si ya hay una entrada del mismo producto en el turno, pregunta si la
  /// reinversión está incluida en ella (6.4): así no se cuenta dos veces.
  Future<void> _addReinvestment(ProductRow p) async {
    final q = await askNumber(context, 'Reinversión: ${p.name}', hint: 'Cantidad adquirida');
    if (q == null || !mounted) return;
    final amount = await askNumber(context, 'Dinero reinvertido en ${q.format()} ${p.name}');
    if (amount == null || !mounted) return;
    final entries = await repo.entriesOf(id, p.id);
    int? covered;
    if (entries.isNotEmpty && mounted) {
      final choice = await showDialog<int>(
        context: context,
        builder: (ctx) => SimpleDialog(
          title: Text('¿Estas ${q.format()} ya están en una entrada de ${p.name}?'),
          children: [
            for (final (eid, eq) in entries)
              SimpleDialogOption(onPressed: () => Navigator.pop(ctx, eid), child: Text('Sí, en la entrada de $eq')),
            SimpleDialogOption(onPressed: () => Navigator.pop(ctx, -1), child: const Text('No, es otra entrada')),
          ],
        ),
      );
      if (choice == null) return;
      covered = choice == -1 ? null : choice;
    }
    await _run(() => repo.addReinvestment(id, p.id, q, amount, coveredByEntryId: covered));
  }

  Future<void> _report(Shift s) {
    final text = v.reports.shiftReport(v.cycle, s);
    return Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (ctx) => Scaffold(
          appBar: AppBar(title: const Text('Informe del turno'), actions: [
            IconButton(tooltip: 'Copiar texto', icon: const Icon(Icons.copy), onPressed: () => copyText(ctx, text)),
          ]),
          body: ListView(padding: const EdgeInsets.symmetric(vertical: 8), children: [ReportView(text)]),
        ),
      ),
    );
  }
}
