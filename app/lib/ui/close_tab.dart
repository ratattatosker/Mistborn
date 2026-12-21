import 'package:control_core/control_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/repo.dart';
import 'common.dart';
import 'inventory_tab.dart';
import 'style.dart';

/// Cierre: estado, cuadre, informe en tarjetas (el texto se copia tal cual),
/// incidencias y revisiones guardadas.
class CloseTab extends StatelessWidget {
  final Repo repo;
  final CycleView v;
  final Future<void> Function() reload;
  const CloseTab(this.repo, this.v, {super.key, required this.reload});

  List<Issue> get _issues => [...Reconciler.financial(v.cycle), ...Reconciler.prices(v.cycle, v.catalog)];

  Future<void> _close(BuildContext context) async {
    final missing = await repo.missingToClose(v);
    final issues = _issues;
    if (!context.mounted) return;
    final warn = [
      for (final m in missing) '• $m',
      for (final i in issues) '• ${i.problem}: ${i.evidence}',
    ];
    final ok = await confirm(
        context,
        'Cerrar ciclo',
        warn.isEmpty
            ? 'Se guarda el informe de cierre. Podrás seguir corrigiendo el ciclo.'
            : 'Avisos:\n${warn.join('\n')}\n\nPuedes cerrar igualmente y corregir después.',
        ok: 'Cerrar');
    if (!ok || !context.mounted) return;
    await guard(context, () => repo.closeCycle(v.row.id));
    await reload();
  }

  Future<void> _reopen(BuildContext context) async {
    final reason = await askText(context, 'Reabrir ciclo', hint: 'Motivo (opcional)');
    if (reason == null || !context.mounted) return;
    await guard(context, () => repo.reopenCycle(v.row.id, reason));
    await reload();
  }

  Future<void> _revisions(BuildContext context) async {
    final revs = await repo.reportRevisions(v.row.id);
    if (!context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => ListView(children: [
        const ListTile(title: Text('Informes guardados al cerrar')),
        if (revs.isEmpty) const ListTile(subtitle: Text('Aún no se ha cerrado.')),
        for (final (at, text) in revs)
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: Text(at.substring(0, 16).replaceFirst('T', ' ')),
            trailing: const Icon(Icons.copy, size: 18),
            onTap: () => copyText(ctx, text),
          ),
      ]),
    );
  }

  /// Mañana y noche de cada día; un turno sin efectivo cuenta 0.
  List<(String, double, double)> _days() {
    double dv(Shift s) => Engine.shift(s).dineroVenta == null ? 0 : toDouble(Engine.shift(s).dineroVenta!);
    final ss = v.cycle.shifts;
    return [
      for (var i = 0; i + 1 < ss.length; i += 2) ('D${i ~/ 2 + 1} · ${ss[i].date.ddmmyyyy.substring(0, 5)}', dv(ss[i]), dv(ss[i + 1])),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final text = v.reports.cycleClose(v.cycle);
    final issues = _issues;
    final bal = v.cycle.finalCount.isEmpty ? null : CycleBalance.of(v.cycle, v.products);
    return ListView(padding: const EdgeInsets.only(top: 6, bottom: 24), children: [
      Panel(v.row.closed ? 'Ciclo cerrado' : 'Ciclo abierto', children: [
        Row(children: [
          Expanded(
            child: FilledButton.icon(
              icon: const Icon(Icons.copy),
              label: const Text('Copiar informe'),
              onPressed: () => copyText(context, text, done: 'Informe copiado'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: v.row.closed
                ? OutlinedButton(onPressed: () => _reopen(context), child: const Text('Reabrir'))
                : OutlinedButton(onPressed: () => _close(context), child: const Text('Cerrar ciclo')),
          ),
        ]),
        const SizedBox(height: 4),
        Wrap(spacing: 4, children: [
          TextButton.icon(
              icon: const Icon(Icons.share_outlined, size: 18),
              label: const Text('Compartir'),
              onPressed: () => shareText(context, 'cierre_${dateKey(v.row.start)}.txt', text)),
          TextButton.icon(
              icon: const Icon(Icons.data_object, size: 18),
              label: const Text('JSON'),
              onPressed: () => shareText(context, 'ciclo_${dateKey(v.row.start)}.json', cycleToJson(v.cycle, v.products, status: v.row.status))),
          TextButton.icon(
              icon: const Icon(Icons.history, size: 18), label: const Text('Guardados'), onPressed: () => _revisions(context)),
        ]),
      ]),
      if (bal != null)
        Panel('Cuadre por inventario', children: [
          Gauge(bal.difference, bal.dineroVenta),
          KV('Según inventario', bal.expected.money()),
          KV('Dinero de Venta', bal.dineroVenta.money()),
        ]),
      Panel('Dinero de Venta por día', children: [DayBars(_days())]),
      if (bal != null) TopProducts(bal.lines),
      if (issues.isNotEmpty)
        Panel('Incidencias (${issues.length})', children: [
          for (final i in issues)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(i.problem, style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(i.evidence),
                Text('Qué hacer: ${i.fix}', style: TextStyle(fontSize: 12, color: context.pal.muted)),
              ]),
            ),
        ]),
      ReportView(text),
    ]);
  }
}
