import 'package:control_core/control_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/repo.dart';
import 'common.dart';

class ShiftScreen extends StatefulWidget {
  final Repo repo;
  final int cycleId, shiftId;
  const ShiftScreen(this.repo, this.cycleId, this.shiftId, {super.key});
  @override
  State<ShiftScreen> createState() => _ShiftScreenState();
}

const _sections = {
  'entrada': 'Entradas',
  'baja': 'Bajas',
  'gasto': 'Gastos',
  'reinversion': 'Reinversiones',
  'precio': 'Cambios de precio',
  'nota': 'Notas',
};

class _ShiftScreenState extends State<ShiftScreen> {
  CycleView? cv;
  Repo get repo => widget.repo;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final x = await repo.loadCycle(widget.cycleId);
    if (mounted) setState(() => cv = x);
  }

  ShiftView get sv => cv!.shifts.firstWhere((s) => s.id == widget.shiftId);

  Future<void> _run(Future<void> Function() f) async {
    await guard(context, f);
    await _load();
  }

  Future<void> _add(String type) async {
    final id = widget.shiftId;
    switch (type) {
      case 'gasto':
        final concept = await askText(context, 'Concepto del gasto', hint: 'Frank, Salario de María…');
        if (concept == null || concept.isEmpty || !mounted) return;
        final amount = await askNumber(context, 'Importe de "$concept"');
        if (amount != null) await _run(() => repo.addExpense(id, concept, amount));
      case 'nota':
        final label = await askText(context, 'Etiqueta', hint: 'Como aparece en el mensaje');
        if (label == null || label.isEmpty || !mounted) return;
        final value = await askText(context, 'Valor de "$label"');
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
            final old = await repo.currentPrice(p.id);
            if (!mounted) return;
            final np = await askNumber(context, '${p.name}: precio nuevo', hint: 'Ahora ${old.money()}');
            if (np == null || !mounted) return;
            final count = await askNumber(context, 'Cantidad que había al cambiar (opcional)',
                hint: 'Vacío o Cancelar si no se sabe');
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
    final entries = await repo.entriesOf(widget.shiftId, p.id);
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
    await _run(() => repo.addReinvestment(widget.shiftId, p.id, q, amount, coveredByEntryId: covered));
  }

  Future<void> _editCash() async {
    final c = await askNumber(context, 'Efectivo del turno', initial: sv.shift.cash);
    if (c != null) await _run(() => repo.updateShift(widget.shiftId, cash: c));
  }

  Future<void> _editWorker() async {
    final w = await askText(context, 'Trabajador', initial: sv.shift.worker ?? '');
    if (w != null) await _run(() => repo.updateShift(widget.shiftId, worker: w));
  }

  @override
  Widget build(BuildContext context) {
    if (cv == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final s = sv.shift, t = Engine.shift(s), closed = cv!.row.closed;
    final tt = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text('${s.date.ddmmyyyy} · ${s.kind.label}'),
        actions: [
          IconButton(
            tooltip: 'Informe del turno',
            icon: const Icon(Icons.receipt_long),
            onPressed: () => showReport(context, 'Informe de turno', cv!.reports.shiftReport(cv!.cycle, s)),
          ),
        ],
      ),
      floatingActionButton: closed
          ? null
          : FloatingActionButton.extended(
              icon: const Icon(Icons.add),
              label: const Text('Añadir'),
              onPressed: () async {
                final type = await showModalBottomSheet<String>(
                  context: context,
                  builder: (ctx) => SafeArea(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      for (final e in _sections.entries)
                        ListTile(title: Text(e.value), onTap: () => Navigator.pop(ctx, e.key)),
                    ]),
                  ),
                );
                if (type != null) await _add(type);
              },
            ),
      body: ListView(padding: const EdgeInsets.only(bottom: 96), children: [
        Card(
          margin: const EdgeInsets.all(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _row('Efectivo', t.cash?.money() ?? 'sin registrar', onTap: closed ? null : _editCash),
              _row('Gastos', t.expenses.money()),
              _row('Reinversiones', t.reinvestments.money()),
              const Divider(),
              _row('Dinero de Venta', t.dineroVenta?.money() ?? 'pendiente', style: tt.titleMedium),
            ]),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.person_outline),
          title: Text(s.worker ?? 'Trabajador sin indicar'),
          onTap: closed ? null : _editWorker,
        ),
        SwitchListTile(
          title: const Text('Turno sin actividad'),
          value: s.noActivity,
          onChanged: closed ? null : (b) => _run(() => repo.updateShift(widget.shiftId, noActivity: b)),
        ),
        for (final e in {..._sections, 'cifra': 'Cifras declaradas (solo para conciliar)'}.entries)
          if (sv.lines.where((l) => l.type == e.key) case final ls when ls.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(e.value, style: tt.titleSmall),
            ),
            for (final l in ls)
              ListTile(
                dense: true,
                title: Text(l.text),
                trailing: closed
                    ? null
                    : IconButton(
                        tooltip: 'Borrar',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          if (await confirm(context, 'Borrar', l.text, ok: 'Borrar')) {
                            await _run(() => repo.deleteLine(l));
                          }
                        },
                      ),
              ),
          ],
      ]),
    );
  }

  Widget _row(String label, String value, {VoidCallback? onTap, TextStyle? style}) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [
            Expanded(child: Text(label, style: style)),
            Text(value, style: style),
            if (onTap != null) const Padding(padding: EdgeInsets.only(left: 6), child: Icon(Icons.edit, size: 16)),
          ]),
        ),
      );
}
