import 'dart:ui' show lerpDouble;

import 'package:control_core/control_core.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/repo.dart';
import 'common.dart';
import 'icons.dart';
import 'message_import_screen.dart';
import 'style.dart';

/// Tipos de línea en el orden del informe que se copia: nombre, título e icono.
const _types = {
  'entrada': ('Entrada', 'Entradas', Ic.packageIn),
  'gasto': ('Gasto', 'Gastos', Ic.banknote),
  'baja': ('Baja', 'Bajas', Ic.packageOut),
  'reinversion': ('Reinversión', 'Reinversión', Ic.cart),
  'precio': ('Cambio de precio', 'Precios', Ic.tag),
  'nota': ('Nota', 'Notas', Ic.receipt),
  'cifra': ('Cifra que traía el mensaje', 'Mensaje', Ic.receipt),
};

/// Turnos (D-12, D-15): selector de los 6 turnos y dos pestañas. «Turno»: el
/// informe en vivo, escrito como una suma, y las tarjetas de añadir fijas
/// debajo. «Ventas»: cuadrícula para anotar rápido con la caja a la vista.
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
  bool selling = false, copied = false;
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

  /// Alto de lo que se toca: [min] en pantallas bajas, [max] en las altas, y
  /// siempre con sitio para la letra elegida.
  double _tall(double min, double max) =>
      MediaQuery.textScalerOf(context)
          .scale(lerpDouble(min, max, ((MediaQuery.sizeOf(context).height - 640) / 360).clamp(0.0, 1.0))!);

  @override
  Widget build(BuildContext context) {
    final s = sv.shift, cash = ShiftCash.of(s, v.catalog, v.cycle.shifts);
    return Column(
      children: [
        _selector(),
        _tabs(),
        if (selling) Expanded(child: _sales(s, cash)) else ...[Expanded(child: _report(s, cash)), _cards(s)],
      ],
    );
  }

  // ---------- Selector y pestañas ----------

  Widget _selector() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 9.5),
    child: Row(
      children: [
        for (var day = 0; day < v.shifts.length ~/ 2; day++)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  textAlign: TextAlign.center,
                  'Día ${day + 1} · ${v.shifts[day * 2].shift.date.ddmmyyyy.substring(0, 5)}',
                  style: ts(13.5, FontWeight.w500, context.pal.muted),
                ),
                for (final x in v.shifts.skip(day * 2).take(2)) _shiftButton(x),
              ],
            ),
          ),
      ],
    ),
  );

  Widget _shiftButton(ShiftView x) {
    final on = x.id == id, pal = context.pal, morning = x.shift.kind == ShiftKind.matutino;
    final fg = on ? context.onAccent : (x.shift.isRecorded ? pal.ink : pal.muted);
    return Padding(
      padding: const EdgeInsets.all(2.5),
      child: Semantics(
        selected: on,
        child: Material(
          color: on ? context.accentColor : pal.card,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => widget.onSelect(x.id),
            child: SizedBox(
              height: _tall(36, 46),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  children: [
                    Icon(morning ? Ic.sun : Ic.moon, size: 16, color: fg),
                    const SizedBox(width: 6),
                    Text(morning ? 'Mañana' : 'Noche', style: ts(15.5, FontWeight.w600, fg)),
                    if (x.shift.isRecorded)
                      Padding(
                        padding: const EdgeInsets.only(left: 5),
                        child: Icon(Ic.check, size: 16, color: on ? fg : pal.positive, semanticLabel: 'con efectivo'),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabs() {
    Widget tab(String text, IconData icon, bool sales) {
      final on = selling == sales, c = on ? context.pal.ink : context.pal.muted;
      return Expanded(
        child: Semantics(
          selected: on,
          child: InkWell(
            onTap: on
                ? null
                : () => setState(() {
                    selling = sales;
                    q = '';
                  }),
            child: Container(
              height: _tall(42, 48),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: on ? context.accentColor : context.pal.line, width: on ? 3 : 1),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 18, color: c),
                  const SizedBox(width: 7),
                  Text(text, style: ts(16.5, FontWeight.w700, c)),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Row(children: [tab('Turno', Ic.receipt, false), tab('Ventas', Ic.store, true)]),
    );
  }

  // ---------- Turno: informe en vivo ----------

  /// La cuenta como se escribe a mano: Efectivo + Gastos + Reinversión =
  /// Dinero de Venta; debajo, los dos turnos del día con su suma, lo que sale
  /// de las ventas anotadas y los movimientos.
  Widget _report(Shift s, ShiftCash cash) {
    final t = Engine.shift(s), pal = context.pal;
    Widget row(String sign, String label, String value, Color c, {Color? bg, bool total = false, VoidCallback? onTap}) {
      final ink = total ? context.onAccent : pal.ink;
      return Material(
        color: bg ?? Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            constraints: BoxConstraints(minHeight: bg == null ? 32 : _tall(46, 52)),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                SizedBox(width: 20, child: Text(sign, style: ts(19, FontWeight.w700, total ? ink : pal.muted))),
                Text(label, style: ts(17, FontWeight.w600, ink)),
                if (onTap != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 7),
                    child: Icon(Ic.pencil, size: 15, color: pal.muted),
                  ),
                const SizedBox(width: 12),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(value, style: ts(total ? 31 : 22, total ? FontWeight.w800 : FontWeight.w700, c)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final rule = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      child: Container(height: 1, color: pal.line),
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      children: [
        Container(
          decoration: BoxDecoration(color: pal.card, borderRadius: BorderRadius.circular(18)),
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _head(s),
              const SizedBox(height: 4),
              row('', 'Efectivo', t.cash?.money() ?? 'Anotar', pal.ink, bg: pal.tile, onTap: _editCash),
              const SizedBox(height: 3),
              row('+', 'Gastos', t.expenses.money(), t.expenses.isZero ? pal.muted : pal.gasto),
              row('+', 'Reinversión', t.reinvestments.money(), t.reinvestments.isZero ? pal.muted : pal.reinversion),
              const SizedBox(height: 4),
              if (t.dineroVenta case final dv?)
                row('=', 'Dinero de Venta', dv.money(), context.onAccent, bg: context.accentColor, total: true)
              else
                row('=', 'Dinero de Venta', '—', pal.muted, bg: pal.tile),
              if (v.shifts.any((x) => x.shift.date == s.date && x.shift.cash != null)) ...[const SizedBox(height: 10), _day(s)],
              if (cash.hasSales) ...[rule, _check(cash)],
              if (sv.lines.isNotEmpty) ...[rule, ..._moves()],
            ],
          ),
        ),
      ],
    );
  }

  Widget _head(Shift s) {
    final pal = context.pal;
    Widget action(IconData icon, String text, VoidCallback onTap) => InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minWidth: 52, minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 19, color: pal.ink),
            const SizedBox(height: 2),
            Text(text, style: ts(13, FontWeight.w600, pal.ink)),
          ],
        ),
      ),
    );
    return Row(
      children: [
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: _editWorker,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 6, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${s.kind.label} · ${s.date.ddmmyyyy.substring(0, 5)}',
                      style: ts(17.5, FontWeight.w700, pal.ink),
                    ),
                  ),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          [s.worker ?? 'Trabajador', if (s.noActivity) 'Sin actividad'].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ts(14.5, FontWeight.w500, pal.muted),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(Ic.pencil, size: 13, color: pal.muted),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        action(Ic.paste, 'Pegar', () async {
          await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => MessageImportScreen(repo, v.row.id)));
          await widget.reload();
        }),
        action(copied ? Ic.check : Ic.copy, copied ? 'Copiado' : 'Copiar', _copy),
        PopupMenuButton<String>(
          iconColor: pal.muted,
          onSelected: (x) =>
              _run(() => x == 'clear' ? repo.updateShift(id, clearCash: true) : repo.updateShift(id, noActivity: !s.noActivity)),
          itemBuilder: (_) => [
            PopupMenuItem(value: 'idle', child: Text(s.noActivity ? 'Quitar «sin actividad»' : 'Marcar sin actividad')),
            if (s.cash != null) const PopupMenuItem(value: 'clear', child: Text('Borrar efectivo')),
          ],
        ),
      ],
    );
  }

  /// La confirmación sale en el propio botón: un aviso flotante taparía las
  /// tarjetas de añadir.
  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: v.reports.shiftReport(v.cycle, sv.shift)));
    if (!mounted) return;
    setState(() => copied = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => copied = false);
  }

  /// Mañana + Noche = Total del día, en efectivo recogido y en Dinero de Venta.
  Widget _day(Shift s) {
    final day = Engine.day(v.cycle, s.date), pal = context.pal;
    Widget cell(String text, TextStyle style, [Alignment to = Alignment.centerRight]) => Expanded(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: to,
        child: Text(text, style: style),
      ),
    );
    Widget line(String label, Dec? Function(ShiftTotals) of, Dec? total) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          cell(label, ts(15.5, FontWeight.w600, pal.ink), Alignment.centerLeft),
          for (final (x, kind) in [(day.morning, ShiftKind.matutino), (day.night, ShiftKind.nocturno)]) ...[
            const SizedBox(width: 10),
            cell((x == null ? null : of(x))?.money() ?? '—', ts(15.5, FontWeight.w600, kind == s.kind ? pal.ink : pal.muted)),
          ],
          const SizedBox(width: 10),
          cell(total?.money() ?? '—', ts(17, FontWeight.w800, pal.ink)),
        ],
      ),
    );
    final head = ts(13.5, FontWeight.w500, pal.muted);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          Row(
            children: [
              cell('Día ${s.date.ddmmyyyy.substring(0, 5)}', head, Alignment.centerLeft),
              for (final h in ['Mañana', 'Noche', 'Total']) ...[const SizedBox(width: 10), cell(h, head)],
            ],
          ),
          line('Recogido', (t) => t.cash, day.cash),
          line('Venta', (t) => t.dineroVenta, day.dineroVenta),
        ],
      ),
    );
  }

  /// Lo que debería haber en caja según lo vendido y, con el efectivo puesto,
  /// cuánto sobra o falta.
  Widget _check(ShiftCash cash) {
    final diff = cash.difference, pal = context.pal, tap = diff != null && !diff.isZero;
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: tap ? () => _forgotten(diff) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Debería haber en caja', style: ts(15.5, FontWeight.w600, pal.ink)),
                  Text('Según tus ventas anotadas', style: ts(13.5, FontWeight.w500, pal.muted)),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(cash.expected.money(), style: ts(15.5, FontWeight.w600, pal.ink)),
                if (diff != null) Text(diffLabel(context, diff).$1, style: ts(17, FontWeight.w700, diffLabel(context, diff).$2)),
              ],
            ),
            if (tap)
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Icon(Ic.chevronRight, size: 20, color: pal.muted),
              ),
          ],
        ),
      ),
    );
  }

  /// Movimientos agrupados por tipo, en el orden del informe que se copia.
  List<Widget> _moves() => [
    for (final MapEntry(key: type, value: (_, title, icon)) in _types.entries)
      if (sv.lines.any((l) => l.type == type))
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: MediaQuery.textScalerOf(context).scale(126),
              padding: const EdgeInsets.fromLTRB(12, 10, 0, 10),
              child: Row(
                children: [
                  Icon(icon, size: 18, color: context.pal.ofType(type)),
                  const SizedBox(width: 7),
                  Text(title, style: ts(15, FontWeight.w700, context.pal.ofType(type))),
                ],
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  for (final l in sv.lines)
                    if (l.type == type) _line(l),
                ],
              ),
            ),
          ],
        ),
    Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      child: Text('Toca un movimiento para editarlo o borrarlo.', style: ts(13.5, FontWeight.w500, context.pal.muted)),
    ),
  ];

  Widget _line(Line l) => InkWell(
    borderRadius: BorderRadius.circular(8),
    onTap: () => _lineMenu(l),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(4, 10, 12, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(l.label, style: ts(15.5, FontWeight.w500, context.pal.ink))),
          if (l.value.isNotEmpty) ...[
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.4),
              child: Text(l.value, textAlign: TextAlign.right, style: ts(15.5, FontWeight.w600, context.pal.ink)),
            ),
          ],
        ],
      ),
    ),
  );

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
              subtitle: Text(shown.mirror ? 'Entrada de una reinversión' : _types[l.type]!.$1),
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

  /// 3 tarjetas arriba y 2 más grandes abajo: tocar = añadir directo. Van
  /// fuera de la lista: siempre a la vista y sin perder el primer toque.
  Widget _cards(Shift s) {
    final t = Engine.shift(s), pal = context.pal, solid = pal.tint == 1;
    Widget card(String type, String title, {bool big = false}) {
      final c = pal.ofType(type), fg = solid ? inkOn(c) : pal.ink, mark = solid ? fg : c, soft = solid ? fg : pal.muted;
      final n = sv.lines.where((l) => l.type == type).length, sum = type == 'reinversion' && n > 0;
      final icon = Icon(_types[type]!.$3, size: 25, color: mark), plus = Icon(Ic.plus, size: 19, color: mark);
      final name = Text(title, style: ts(16, FontWeight.w700, fg).copyWith(height: 1.1));
      final count = Text(sum ? t.reinvestments.money() : '$n', style: ts(14.5, FontWeight.w600, soft));
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: Material(
            color: Color.alphaBlend(c.withValues(alpha: pal.tint), pal.card),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: pal.tint == 0 ? BorderSide(color: pal.line) : BorderSide.none,
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => _add(type),
              child: Container(
                height: big ? _tall(54, 72) : _tall(62, 82),
                padding: EdgeInsets.symmetric(horizontal: 11, vertical: _tall(7, 11)),
                child: big
                    ? Row(
                        children: [
                          icon,
                          const SizedBox(width: 10),
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [name, if (sum) count]),
                            ),
                          ),
                          if (n > 0 && !sum) Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: count),
                          plus,
                        ],
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(children: [icon, const Spacer(), plus]),
                          Row(
                            children: [
                              Expanded(
                                child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: name),
                              ),
                              if (n > 0) Padding(padding: const EdgeInsets.only(left: 6), child: count),
                            ],
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(9, 0, 9, 5),
      child: Column(
        children: [
          Row(children: [card('entrada', 'Entradas'), card('baja', 'Bajas'), card('gasto', 'Gastos')]),
          Row(children: [card('reinversion', 'Reinversión', big: true), card('precio', 'Cambio de\nprecio', big: true)]),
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
    final diff = cash.difference, over = diff != null && !diff.isNegative;
    return Column(
      children: [
        // Siempre a la vista: lo que debería haber, lo que hay y si cuadra.
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 12, 4),
          child: Row(
            children: [
              Expanded(child: Figure('Debería haber', cash.hasSales ? cash.expected.money() : '—')),
              const SizedBox(width: 8),
              Expanded(child: Figure('Hay en caja', s.cash?.money() ?? 'Anotar', onTap: _editCash)),
              const SizedBox(width: 8),
              Expanded(
                child: diff == null || diff.isZero
                    ? Figure('Diferencia', diff == null ? '—' : 'Cuadra', color: context.pal.muted)
                    : Figure(
                        over ? 'Sobra' : 'Falta',
                        (over ? diff : -diff).money(),
                        color: diffLabel(context, diff).$2,
                        icon: Ic.chevronRight,
                        onTap: () => _forgotten(diff),
                      ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: TextField(
            decoration: const InputDecoration(prefixIcon: Icon(Icons.search, size: 20), hintText: 'Buscar producto'),
            onChanged: (x) => setState(() => q = x),
          ),
        ),
        if (s.sales.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              'Toca para sumar uno. Mantén pulsado para escribir la cantidad.',
              style: ts(13.5, FontWeight.w500, context.pal.muted),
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
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisExtent: _tall(116, 136),
                    crossAxisSpacing: 7,
                    mainAxisSpacing: 7,
                  ),
                  itemBuilder: (_, i) => _tile(list[i], sold[list[i].id]),
                ),
        ),
      ],
    );
  }

  /// Un toque suma una unidad, «−» la quita y mantener pulsado deja escribirla.
  Widget _tile(Product p, Dec? qty) {
    final on = qty != null, pal = context.pal, c = pal.ofProduct(p.name), a = context.accentColor, onA = context.onAccent;
    final (bg, fg, mark) = switch (pal.finish) {
      Finish.plain => on ? (a, onA, onA) : (pal.card, pal.ink, c),
      Finish.solid => on ? (c, inkOn(c), inkOn(c)) : (Color.alphaBlend(c.withValues(alpha: 0.26), pal.bg), pal.ink, c),
      Finish.priceTag => (pal.card, pal.ink, c),
    };
    final tag = pal.finish == Finish.priceTag, tagBg = on ? a : const Color(0xFFF5EFE1), foot = tag ? inkOn(tagBg) : fg;
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _run(() => repo.addSale(id, int.parse(p.id), p.unit)),
        onLongPress: () => _setQty(p, qty),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 9, 10, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(productLook(p.name).$1, size: 26, color: mark),
                        const SizedBox(width: 6),
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(qty?.format() ?? '', style: ts(27, FontWeight.w800, tag ? a : fg).copyWith(height: 1)),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      p.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: ts(15, FontWeight.w600, fg).copyWith(height: 1.1),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              height: _tall(36, 44),
              color: tag ? tagBg : null,
              padding: const EdgeInsets.only(left: 10),
              child: Row(
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _priceNow(p).money(),
                        style: ts(tag ? 17 : 15, tag ? FontWeight.w800 : FontWeight.w600, tag || on ? foot : pal.muted),
                      ),
                    ),
                  ),
                  if (on)
                    Tooltip(
                      message: 'Quitar uno',
                      child: InkWell(
                        onTap: () => _run(() => repo.addSale(id, int.parse(p.id), -p.unit)),
                        child: Container(
                          width: 48,
                          margin: const EdgeInsets.all(4),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: foot.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                          child: Icon(Ic.minus, size: 20, color: foot),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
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
      final sug =
          suggestForgotten(diff, [for (final p in v.products) (product: p, price: _priceNow(p))], weight: weight, limit: 40)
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
                      FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: ctx.pal.tile, foregroundColor: ctx.pal.ink),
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
