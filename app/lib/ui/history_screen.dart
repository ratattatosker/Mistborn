import 'package:control_core/control_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/repo.dart';
import 'common.dart';
import 'shell.dart';
import 'style.dart';

/// Histórico: todos los ciclos en tarjetas con sus cifras.
class HistoryScreen extends StatefulWidget {
  final Repo repo;
  const HistoryScreen(this.repo, {super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<CycleView>? cycles;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rows = await widget.repo.cycles();
    final out = [for (final r in rows) await widget.repo.loadCycle(r.id)];
    if (mounted) setState(() => cycles = out);
  }

  Future<void> _open(int id) async {
    await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => CycleShell(widget.repo, cycleId: id)));
    await _load();
  }

  Future<void> _delete(CycleView v) async {
    final ok = await confirm(
        context,
        'Borrar ciclo',
        'Se borra el ciclo ${v.row.start.ddmmyyyy} con sus turnos, ventas, conteos e importaciones. '
            'Antes se guarda una copia de seguridad automática.',
        ok: 'Borrar');
    if (!ok || !mounted) return;
    await guard(context, () => widget.repo.deleteCycle(v.row.id));
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final cs = cycles;
    return Scaffold(
      appBar: AppBar(title: const Text('Histórico')),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Nuevo ciclo'),
        onPressed: () async {
          final id = await createCycleFlow(context, widget.repo);
          if (id != null) await _open(id);
        },
      ),
      body: cs == null
          ? const Center(child: CircularProgressIndicator())
          : cs.isEmpty
              ? const Center(child: Text('Aún no hay ciclos.'))
              : ListView(padding: const EdgeInsets.only(top: 8, bottom: 96), children: [for (final v in cs) _card(v)]),
    );
  }

  Widget _card(CycleView v) {
    final days = Engine.days(v.cycle);
    Dec sum(Dec? Function(DayTotals) f) => days.fold(Dec.zero, (a, d) => a + (f(d) ?? Dec.zero));
    final complete = days.every((d) => d.complete);
    final bal = v.cycle.finalCount.isEmpty ? null : CycleBalance.of(v.cycle, v.products);
    final diff = bal == null ? null : diffLabel(context, bal.difference);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _open(v.row.id),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${v.row.start.ddmmyyyy} – ${v.row.end.ddmmyyyy}',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 4),
                Text(v.row.closed ? 'Cerrado' : 'Abierto',
                    style: TextStyle(fontSize: 12, color: v.row.closed ? context.pal.muted : context.pal.positive)),
                const SizedBox(height: 8),
                Wrap(spacing: 20, runSpacing: 4, children: [
                  Figure('Dinero de Venta${complete ? '' : ' (parcial)'}', sum((d) => d.dineroVenta ?? _partial(d)).money()),
                  Figure('Recogido', sum((d) => d.cash ?? _partialCash(d)).money()),
                  if (diff != null) Figure('Inventario', diff.$1, color: diff.$2),
                ]),
              ]),
            ),
            PopupMenuButton<String>(
              onSelected: (_) => _delete(v),
              itemBuilder: (_) => const [PopupMenuItem(value: 'del', child: Text('Borrar ciclo'))],
            ),
          ]),
        ),
      ),
    );
  }

  static Dec? _partial(DayTotals d) => (d.morning?.dineroVenta ?? Dec.zero) + (d.night?.dineroVenta ?? Dec.zero);
  static Dec? _partialCash(DayTotals d) => (d.morning?.cash ?? Dec.zero) + (d.night?.cash ?? Dec.zero);
}
