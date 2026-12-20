import 'package:control_core/control_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/repo.dart';
import 'common.dart';
import 'count_screen.dart';
import 'import_screen.dart';
import 'imports_screen.dart';
import 'message_import_screen.dart';
import 'shift_screen.dart';

class CycleScreen extends StatefulWidget {
  final Repo repo;
  final int cycleId;
  const CycleScreen(this.repo, this.cycleId, {super.key});
  @override
  State<CycleScreen> createState() => _CycleScreenState();
}

class _CycleScreenState extends State<CycleScreen> {
  CycleView? v;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final x = await widget.repo.loadCycle(widget.cycleId);
    if (mounted) setState(() => v = x);
  }

  Future<void> _go(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));
    await _load();
  }

  Future<void> _close() async {
    final missing = await widget.repo.missingToClose(v!);
    if (!mounted) return;
    if (missing.isNotEmpty) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Falta para cerrar'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView(shrinkWrap: true, children: [for (final m in missing) Text('• $m')]),
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Entendido'))],
        ),
      );
      return;
    }
    final issues = _allIssues;
    final body = issues.isEmpty
        ? 'Se guardará el informe de cierre y el ciclo quedará cerrado.'
        : 'Hay ${issues.length} aviso(s):\n${issues.map((i) => '• ${i.problem}: ${i.evidence}').join('\n')}\n\n¿Cerrar igualmente?';
    if (!await confirm(context, 'Cerrar ciclo', body, ok: 'Cerrar')) return;
    if (!mounted) return;
    String? text;
    if (await guard(context, () async => text = await widget.repo.closeCycle(widget.cycleId)) && mounted) {
      await showReport(context, 'Cierre de ciclo', text!);
    }
    await _load();
  }

  Future<void> _reopen() async {
    final reason = await askText(context, 'Motivo de la reapertura');
    if (reason == null || !mounted) return;
    await guard(context, () => widget.repo.reopenCycle(widget.cycleId, reason));
    await _load();
  }

  List<Issue> get _allIssues => [
        ...Reconciler.financial(v!.cycle),
        ...Reconciler.prices(v!.cycle, {for (final p in v!.products) p.id: p}),
      ];

  Future<void> _issues() => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (ctx) {
          final issues = _allIssues;
          return SizedBox(
            height: MediaQuery.of(ctx).size.height * 0.8,
            child: ListView(children: [
              ListTile(title: Text('Incidencias (${issues.length})')),
              if (issues.isEmpty) const ListTile(title: Text('Ninguna: las cifras cuadran.')),
              for (final i in issues)
                ListTile(
                  leading: Icon(i.blocking ? Icons.error_outline : Icons.warning_amber),
                  title: Text(i.problem),
                  subtitle: Text('${i.evidence}\nCausa probable: ${i.cause}\nQué hacer: ${i.fix}'),
                  isThreeLine: true,
                ),
            ]),
          );
        },
      );

  Future<void> _revisions() async {
    final revs = await widget.repo.reportRevisions(widget.cycleId);
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => ListView(children: [
        const ListTile(title: Text('Revisiones del informe de cierre')),
        for (final (at, text) in revs)
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: Text(at.substring(0, 16).replaceFirst('T', ' ')),
            onTap: () => showReport(ctx, 'Cierre guardado', text),
          ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final v = this.v;
    if (v == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final closed = v.row.closed;
    final days = Engine.days(v.cycle);
    return Scaffold(
      appBar: AppBar(
        title: Text('Ciclo ${v.row.start.ddmmyyyy}'),
        actions: [
          IconButton(
            tooltip: 'Vista previa del cierre',
            icon: const Icon(Icons.receipt_long),
            onPressed: () => showReport(context, 'Vista previa del cierre', v.reports.cycleClose(v.cycle)),
          ),
          PopupMenuButton<String>(
            onSelected: (a) => switch (a) {
              'close' => _close(),
              'reopen' => _reopen(),
              'issues' => _issues(),
              'import' => _go(ImportScreen(widget.repo, widget.cycleId)),
              'msg' => _go(MessageImportScreen(widget.repo, widget.cycleId)),
              'imports' => _go(ImportsScreen(widget.repo, widget.cycleId)),
              'json' => shareText(context, 'ciclo_${dateKey(v.row.start)}.json',
                  cycleToJson(v.cycle, v.products, status: v.row.status)),
              'csv' => shareText(context, 'inventario_final_${dateKey(v.row.start)}.csv',
                  finalInventoryCsv(v.cycle, v.products)),
              _ => _revisions(),
            },
            itemBuilder: (_) => [
              if (!closed) const PopupMenuItem(value: 'close', child: Text('Cerrar ciclo')),
              if (closed) const PopupMenuItem(value: 'reopen', child: Text('Reabrir ciclo')),
              const PopupMenuItem(value: 'issues', child: Text('Incidencias')),
              if (!closed) const PopupMenuItem(value: 'msg', child: Text('Importar mensaje de turno')),
              if (!closed) const PopupMenuItem(value: 'import', child: Text('Importar inventario (texto)')),
              const PopupMenuItem(value: 'imports', child: Text('Importaciones')),
              const PopupMenuItem(value: 'json', child: Text('Exportar ciclo (JSON)')),
              const PopupMenuItem(value: 'csv', child: Text('Exportar inventario final (CSV)')),
              const PopupMenuItem(value: 'revs', child: Text('Informes guardados')),
            ],
          ),
        ],
      ),
      body: ListView(children: [
        if (closed)
          const MaterialBanner(
            content: Text('Ciclo cerrado. Para corregir, reábrelo indicando el motivo.'),
            leading: Icon(Icons.lock_outline),
            actions: [SizedBox.shrink()],
          ),
        for (var i = 0; i < days.length; i++) ...[
          ListTile(
            dense: true,
            title: Text('Día ${i + 1} — ${days[i].date.ddmmyyyy}', style: Theme.of(context).textTheme.titleSmall),
            subtitle: Text(days[i].complete
                ? 'Recogido ${days[i].cash!.money()} · Dinero de Venta ${days[i].dineroVenta!.money()}'
                : 'Acumulado diario incompleto'),
          ),
          for (final sv in v.shifts.where((s) => s.shift.date == days[i].date)) _shiftTile(sv),
          const Divider(),
        ],
        ListTile(
          leading: const Icon(Icons.inventory_outlined),
          title: const Text('Inventario inicial'),
          subtitle: Text('${v.cycle.openingCount.length} productos contados'),
          onTap: () => _go(CountScreen(widget.repo, v.row.id, 'inicial')),
        ),
        ListTile(
          leading: const Icon(Icons.fact_check_outlined),
          title: const Text('Inventario final'),
          subtitle: Text('${v.cycle.finalCount.length} productos contados'),
          onTap: () => _go(CountScreen(widget.repo, v.row.id, 'final')),
        ),
        const SizedBox(height: 24),
      ]),
    );
  }

  Widget _shiftTile(ShiftView sv) {
    final s = sv.shift, t = Engine.shift(s);
    final sub = s.noActivity
        ? 'Sin actividad'
        : t.cash == null
            ? 'Falta el efectivo'
            : 'Efectivo ${t.cash!.money()} · Dinero de Venta ${t.dineroVenta!.money()}';
    return ListTile(
      leading: Icon(s.kind == ShiftKind.matutino ? Icons.wb_sunny_outlined : Icons.nightlight_outlined),
      title: Text('${s.kind.label}${s.worker != null ? ' · ${s.worker}' : ''}'),
      subtitle: Text(sub, style: t.cash == null && !s.noActivity ? const TextStyle(color: Colors.orange) : null),
      trailing: Text('${sv.lines.length}'),
      onTap: () => _go(ShiftScreen(widget.repo, widget.cycleId, sv.id)),
    );
  }
}
