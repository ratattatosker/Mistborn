import 'package:control_core/control_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/repo.dart';
import 'common.dart';
import 'message_import_screen.dart';
import 'style.dart';

const _labels = {
  'entrada': 'Entrada',
  'baja': 'Baja',
  'gasto': 'Gasto',
  'reinversion': 'Reinversión',
  'precio': 'Cambio de precio',
  'nota': 'Nota',
  'cifra': 'Cifra declarada',
};
const _icons = {
  'entrada': Icons.south_west_rounded,
  'baja': Icons.heart_broken_outlined,
  'gasto': Icons.payments_outlined,
  'reinversion': Icons.shopping_cart_outlined,
  'precio': Icons.sell_outlined,
  'nota': Icons.sticky_note_2_outlined,
  'cifra': Icons.fact_check_outlined,
};

Color _typeColor(BuildContext c, String t) => switch (t) {
  'entrada' => c.pal.entrada,
  'baja' => c.pal.baja,
  'gasto' => c.pal.gasto,
  'reinversion' => c.pal.reinversion,
  'precio' => c.pal.precio,
  _ => c.pal.muted,
};

/// Turnos (D-12): selector de los 6 turnos y dos pestañas. «Turno»: informe
/// en vivo arriba y tarjetas de movimiento debajo (tocar = añadir). «Ventas»:
/// cuadrícula para anotar rápido con la caja siempre a la vista.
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
  bool selling = false;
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

  /// Precio vigente ahora en este turno (tras sus cambios de precio).
  Dec _priceNow(Product p) => Engine.priceAt(p, v.cycle.shifts, Instant(sv.shift.date, sv.shift.kind, 1 << 40));

  @override
  Widget build(BuildContext context) {
    final s = sv.shift;
    final cash = ShiftCash.of(s, v.catalog, v.cycle.shifts);
    return Column(
      children: [
        _selector(),
        _switch(),
        Expanded(child: selling ? _sales(s, cash) : _turn(s, cash)),
      ],
    );
  }

  // ---------- Selector y pestañas ----------

  Widget _selector() => Padding(
    padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
    child: Row(
      children: [
        for (var day = 0; day < v.shifts.length ~/ 2; day++)
          Expanded(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Text(
                    'Día ${day + 1} · ${v.shifts[day * 2].shift.date.ddmmyyyy.substring(0, 5)}',
                    style: TextStyle(fontSize: 11.5, color: context.pal.muted),
                  ),
                ),
                for (final x in v.shifts.skip(day * 2).take(2)) _shiftButton(x),
              ],
            ),
          ),
      ],
    ),
  );

  Widget _shiftButton(ShiftView x) {
    final on = x.id == id, a = context.accentColor, fg = Theme.of(context).colorScheme.onPrimary;
    return Padding(
      padding: const EdgeInsets.all(2.5),
      child: Material(
        color: on ? a : context.pal.tile,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: on ? a : context.pal.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => widget.onSelect(x.id),
          child: SizedBox(
            height: 34,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  x.shift.kind == ShiftKind.matutino ? Icons.wb_sunny_outlined : Icons.nightlight_outlined,
                  size: 15,
                  color: on ? fg : context.pal.muted,
                ),
                const SizedBox(width: 4),
                Text(
                  x.shift.kind == ShiftKind.matutino ? 'Mañana' : 'Noche',
                  style: TextStyle(fontWeight: FontWeight.w700, color: on ? fg : null),
                ),
                if (x.shift.isRecorded)
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Icon(Icons.check_circle, size: 13, color: on ? fg : context.pal.positive),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _switch() {
    Widget pill(String t, IconData i, bool on, VoidCallback f) => Expanded(
      child: GestureDetector(
        onTap: f,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 40,
          decoration: BoxDecoration(
            color: on ? context.accentColor.withValues(alpha: 0.18) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(i, size: 18, color: on ? context.accentColor : context.pal.muted),
              const SizedBox(width: 6),
              Text(
                t,
                style: TextStyle(fontWeight: FontWeight.w700, color: on ? context.accentColor : context.pal.muted),
              ),
            ],
          ),
        ),
      ),
    );
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.pal.line),
      ),
      child: Row(
        children: [
          pill('Turno', Icons.receipt_long_outlined, !selling, () => setState(() => selling = false)),
          pill('Ventas', Icons.point_of_sale_outlined, selling, () => setState(() => selling = true)),
        ],
      ),
    );
  }

  // ---------- Turno: informe en vivo + tarjetas ----------

  Widget _turn(Shift s, ShiftCash cash) =>
      ListView(padding: const EdgeInsets.only(bottom: 24), children: [_report(s, cash), _cards(s)]);

  Widget _report(Shift s, ShiftCash cash) {
    final t = Engine.shift(s), day = Engine.day(v.cycle, s.date);
    final diff = cash.difference;
    final dl = diff == null ? null : diffLabel(context, diff);
    final a = context.accentColor, muted = context.pal.muted;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: context.pal.line),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [a.withValues(alpha: 0.22), Theme.of(context).colorScheme.surface],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(16, 10, 6, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${s.kind.label} · ${s.date.ddmmyyyy}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      [s.worker ?? 'Sin trabajador', if (s.noActivity) 'Sin actividad'].join(' · '),
                      style: TextStyle(fontSize: 12, color: muted),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Importar mensaje',
                icon: const Icon(Icons.move_to_inbox_outlined),
                onPressed: () async {
                  await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => MessageImportScreen(repo, v.row.id)));
                  await widget.reload();
                },
              ),
              IconButton(
                tooltip: 'Copiar informe',
                icon: const Icon(Icons.copy_rounded),
                onPressed: () => copyText(context, v.reports.shiftReport(v.cycle, s), done: 'Informe del turno copiado'),
              ),
              PopupMenuButton<String>(
                onSelected: (x) => switch (x) {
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
            ],
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Figure(
                    'Efectivo',
                    t.cash?.money() ?? 'Anotar',
                    big: true,
                    onTap: _editCash,
                    color: t.cash == null ? a : null,
                  ),
                ),
                Expanded(
                  child: Figure(
                    'Diferencia',
                    dl?.$1 ?? (cash.hasSales ? 'Falta efectivo' : 'Sin ventas'),
                    big: dl != null,
                    color: dl?.$2 ?? muted,
                    onTap: diff == null || diff.isZero ? null : () => _forgotten(diff),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Row(
              children: [
                Expanded(child: Figure('Caja esperada', cash.hasSales ? cash.expected.money() : '—')),
                Expanded(child: Figure('Dinero de Venta', t.dineroVenta?.money() ?? 'pendiente')),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Row(
              children: [
                Expanded(child: Figure('Gastos', t.expenses.money(), color: context.pal.gasto)),
                Expanded(child: Figure('Reinversiones', t.reinvestments.money(), color: context.pal.reinversion)),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.fromLTRB(0, 8, 10, 4),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: context.pal.tile, borderRadius: BorderRadius.circular(14)),
            child: Column(
              children: [
                KV('Dinero recogido del día', day.cash?.money() ?? '—'),
                KV('Dinero de Venta del día', day.dineroVenta?.money() ?? '—', strong: true),
              ],
            ),
          ),
          if (cash.hasSales)
            Padding(
              padding: const EdgeInsets.only(right: 10, top: 4),
              child: KV('Ventas anotadas', cash.noted.money(), onTap: () => setState(() => selling = true)),
            ),
          if (sv.lines.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text('Movimientos · toca para editar o borrar', style: TextStyle(fontSize: 12, color: muted)),
            for (final l in sv.lines) _line(l),
          ],
        ],
      ),
    );
  }

  Widget _line(Line l) {
    final c = _typeColor(context, l.type);
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => _lineMenu(l),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 7, 10, 7),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(color: c.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(8)),
              child: Icon(_icons[l.type], size: 16, color: c),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(l.text)),
          ],
        ),
      ),
    );
  }

  Future<void> _lineMenu(Line shown) async {
    // La entrada reflejada de una reinversión se edita y borra como la reinversión.
    final l = shown.mirror ? Line(shown.table, shown.id, 'reinversion', shown.text) : shown;
    final a = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(l.text, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(shown.mirror ? 'Entrada de una reinversión' : _labels[l.type]!),
            ),
            if (l.type != 'cifra')
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Editar'),
                onTap: () => Navigator.pop(ctx, 'edit'),
              ),
            ListTile(
              leading: Icon(Icons.delete_outline, color: context.pal.negative),
              title: Text('Borrar', style: TextStyle(color: context.pal.negative)),
              onTap: () => Navigator.pop(ctx, 'del'),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (a == 'del') await _run(() => repo.deleteLine(l));
    if (a == 'edit') await _editLine(l);
  }

  Future<void> _editLine(Line l) async {
    final r = await repo.lineRow(l);
    if (!mounted) return;
    Dec? d(String k) => r[k] == null ? null : Dec.parse(r[k] as String);
    final upd = <String, Object?>{};
    switch (l.type) {
      case 'entrada' || 'baja':
        final x = await askNumber(context, 'Cantidad', initial: d('qty'));
        if (x != null) upd['qty'] = x.toCanonical();
      case 'reinversion':
        final x = await askNumber(context, 'Cantidad adquirida', initial: d('qty'));
        if (x == null || !mounted) return;
        final m = await askNumber(context, 'Dinero reinvertido', initial: d('amount'));
        if (m == null) return;
        upd.addAll({'qty': x.toCanonical(), 'amount': m.toCanonical()});
      case 'precio':
        final x = await askNumber(context, 'Precio nuevo', initial: d('new_price'));
        if (x == null || !mounted) return;
        final n = await askNumber(context, 'Cantidad que había al cambiar (opcional)', initial: d('qty'));
        upd.addAll({'new_price': x.toCanonical(), 'qty': n?.toCanonical()});
      case 'gasto':
        final c = await askText(context, 'Concepto', initial: r['concept'] as String? ?? '');
        if (c == null || !mounted) return;
        final m = await askNumber(context, 'Importe de «$c»', initial: d('amount'));
        if (m == null) return;
        upd.addAll({'concept': c.trim(), 'amount': m.toCanonical()});
      case 'nota':
        final x = await askText(context, 'Valor de «${r['label']}»', initial: r['value'] as String? ?? '');
        if (x != null) upd['value'] = x.trim();
    }
    if (upd.isNotEmpty) await _run(() => repo.updateLine(l, upd));
  }

  /// 3 tarjetas arriba y 2 más grandes abajo: tocar = añadir directo.
  Widget _cards(Shift s) {
    final t = Engine.shift(s);
    int n(String type) => sv.lines.where((l) => l.type == type).length;
    Widget card(String type, String title, String sub, {bool big = false}) {
      final c = _typeColor(context, type);
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Material(
            color: Theme.of(context).colorScheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: c.withValues(alpha: 0.35)),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => _add(type),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: big ? 20 : 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [c.withValues(alpha: 0.20), Colors.transparent],
                  ),
                ),
                child: big
                    ? Row(
                        children: [
                          Icon(_icons[type], color: c, size: 30),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                                Text(
                                  sub,
                                  style: TextStyle(color: c, fontWeight: FontWeight.w700, fontFeatures: tabular),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.add_rounded, color: c),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(_icons[type], color: c, size: 26),
                              const Spacer(),
                              Icon(Icons.add_rounded, color: c, size: 20),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
                          Text(
                            sub,
                            style: TextStyle(color: c, fontSize: 12.5, fontWeight: FontWeight.w700, fontFeatures: tabular),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      );
    }

    String count(int k) => k == 0 ? 'Ninguna' : '$k';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                card('entrada', 'Entradas', count(n('entrada'))),
                card('baja', 'Bajas', count(n('baja'))),
                card('gasto', 'Gastos', t.expenses.money()),
              ],
            ),
          ),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                card('reinversion', 'Reinversión', t.reinvestments.money(), big: true),
                card('precio', 'Cambio de precio', n('precio') == 0 ? 'Ninguno' : '${n('precio')}', big: true),
              ],
            ),
          ),
        ],
      ),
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

  Future<void> _add(String type) async {
    if (type == 'gasto') {
      final concept = await askText(context, 'Concepto del gasto', hint: 'Frank, Salario de María…');
      if (concept == null || concept.isEmpty || !mounted) return;
      final amount = await askNumber(context, 'Importe de «$concept»');
      if (amount != null) await _run(() => repo.addExpense(id, concept, amount));
      return;
    }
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
        final old = _priceNow(v.catalog['${p.id}']!);
        final np = await askNumber(context, '${p.name}: precio nuevo', hint: 'Ahora ${old.money()}');
        if (np == null || !mounted) return;
        final count = await askNumber(
          context,
          'Cantidad que había al cambiar (opcional)',
          hint: 'Sirve para cobrar cada parte a su precio',
        );
        await _run(() => repo.addPriceChange(id, p.id, old, np, countAtChange: count));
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

  // ---------- Ventas ----------

  Widget _sales(Shift s, ShiftCash cash) {
    final sold = {for (final x in s.sales) x.productId: x.qty};
    final k = normalizeKey(q);
    final list = v.products.where((p) => k.isEmpty || normalizeKey(p.name).contains(k)).toList()
      ..sort((a, b) {
        final r = (rank[b.id] ?? 0).compareTo(rank[a.id] ?? 0);
        return r != 0 ? r : a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
    final diff = cash.difference;
    final dl = diff == null ? null : diffLabel(context, diff);
    return Column(
      children: [
        // Barra fija: lo anotado, lo esperado y si cuadra con el efectivo.
        Container(
          margin: const EdgeInsets.fromLTRB(12, 4, 12, 6),
          padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.pal.line),
          ),
          child: Row(
            children: [
              Expanded(child: Figure('Esperado', cash.hasSales ? cash.expected.money() : '—')),
              Expanded(child: Figure('Efectivo', s.cash?.money() ?? 'Anotar', onTap: _editCash)),
              Expanded(
                child: Figure(
                  'Diferencia',
                  dl?.$1 ?? '—',
                  color: dl?.$2,
                  onTap: diff == null || diff.isZero ? null : () => _forgotten(diff),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
          child: TextField(
            decoration: const InputDecoration(prefixIcon: Icon(Icons.search, size: 20), hintText: 'Buscar producto'),
            onChanged: (x) => setState(() => q = x),
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? Center(
                  child: Text('No hay productos: añádelos en el Catálogo.', style: TextStyle(color: context.pal.muted)),
                )
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                  itemCount: list.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisExtent: 128,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemBuilder: (_, i) => _tile(list[i], sold[list[i].id]),
                ),
        ),
      ],
    );
  }

  Widget _tile(Product p, Dec? qty) {
    final on = qty != null, c = productColor(p.name);
    return Material(
      color: on ? c.withValues(alpha: 0.16) : Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: on ? c : context.pal.line, width: on ? 1.5 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _run(() => repo.addSale(id, int.parse(p.id), p.unit)),
        onLongPress: () => _setQty(p, qty),
        child: Padding(
          padding: const EdgeInsets.all(9),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProductAvatar(p.name, size: 30),
                  const Spacer(),
                  if (on)
                    Flexible(
                      flex: 3,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          qty.format(),
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: c, fontFeatures: tabular),
                        ),
                      ),
                    ),
                ],
              ),
              const Spacer(),
              Text(
                p.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12.5, height: 1.15, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 2),
              Text(
                _priceNow(p).money(),
                style: TextStyle(fontSize: 11.5, color: context.pal.muted, fontFeatures: tabular),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _setQty(Product p, Dec? qty) async {
    final n = await askNumber(
      context,
      'Vendido: ${p.name}',
      initial: qty,
      hint: p.unit == Dec.int(1) ? 'Cantidad (0 borra)' : 'Cantidad: ${p.unit.format()} = 1 suelto (0 borra)',
    );
    if (n != null) await _run(() => repo.setSale(id, int.parse(p.id), n));
  }

  // ---------- Olvidos ----------

  /// Si sobra dinero: combinaciones de productos que dan justo esa cifra.
  Future<void> _forgotten(Dec diff) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) {
      if (diff.isNegative) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          child: Text(
            'En caja hay ${(-diff).money()} menos de lo anotado. Revisa ventas anotadas de más, '
            'gastos o reinversiones sin anotar.',
          ),
        );
      }
      final weight = {for (final p in v.products) p.id: (rank[p.id] ?? 0)};
      // Descarta combinaciones con más unidades de las que hubo (inicial + entradas).
      final stock = <String, Dec>{...v.cycle.openingCount};
      for (final sh in v.cycle.shifts) {
        for (final i in Engine.physicalIns(sh)) {
          stock[i.productId] = (stock[i.productId] ?? Dec.zero) + i.qty;
        }
      }
      final sug = suggestForgotten(diff, [for (final p in v.products) (product: p, price: _priceNow(p))],
              weight: weight, limit: 40)
          .where((x) => stock.isEmpty || x.items.every((i) => i.qty.compareTo(stock[i.product.id] ?? Dec.zero) <= 0))
          .take(5)
          .toList();
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 12, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Posibles ventas sin anotar',
                style: Theme.of(ctx).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              Text('Sobran ${diff.money()}. Combinaciones que dan justo esa cifra:', style: TextStyle(color: ctx.pal.muted)),
              const SizedBox(height: 8),
              if (sug.isEmpty) const Text('Ninguna combinación de hasta tres productos da justo esa cifra.'),
              for (final x in sug)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      ProductAvatar(x.items.first.product.name, size: 28),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          [for (final i in x.items) '${qtyLabel(i.qty, i.product.unit)} ${i.product.name}'].join(' + '),
                        ),
                      ),
                      FilledButton.tonal(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _run(() async {
                            for (final i in x.items) {
                              await repo.addSale(id, int.parse(i.product.id), i.qty);
                            }
                          });
                        },
                        child: const Text('Anotar'),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}
