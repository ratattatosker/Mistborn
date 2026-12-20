import 'package:control_core/control_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/repo.dart';

/// Estadísticas por ciclo (17). Solo dinero agregado, gastos, reinversiones,
/// bajas y diferencias no explicadas: nunca ventas ni unidades vendidas.
class StatsScreen extends StatefulWidget {
  final Repo repo;
  const StatsScreen(this.repo, {super.key});
  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  List<CycleView>? cycles;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rows = await widget.repo.cycles();
    final out = [for (final c in rows) await widget.repo.loadCycle(c.id)];
    if (mounted) setState(() => cycles = out);
  }

  @override
  Widget build(BuildContext context) {
    final cs = cycles;
    return Scaffold(
      appBar: AppBar(title: const Text('Estadísticas')),
      body: cs == null
          ? const Center(child: CircularProgressIndicator())
          : cs.isEmpty
              ? const Center(child: Text('Sin ciclos'))
              : ListView(children: [for (final v in cs) _cycleCard(v)]),
    );
  }

  Widget _cycleCard(CycleView v) {
    final days = Engine.days(v.cycle);
    final complete = days.every((d) => d.complete);
    Dec sum(Iterable<Dec> xs) => xs.fold(Dec.zero, (a, b) => a + b);
    final st = CycleStats.of(v.cycle, v.products);
    final names = {for (final p in v.products) p.id: p.name};
    final tt = Theme.of(context).textTheme;
    Widget kv(String k, String val) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(children: [Expanded(child: Text(k)), Text(val)]),
        );
    Widget head(String s) =>
        Padding(padding: const EdgeInsets.only(top: 12, bottom: 4), child: Text(s, style: tt.titleSmall));
    final changes = [
      for (final s in v.cycle.shifts)
        for (final pc in s.priceChanges)
          '${s.date.ddmmyyyy} ${s.kind.label}: ${names[pc.productId]} ${pc.oldPrice.money()} → ${pc.newPrice.money()}'
    ];
    return Card(
      margin: const EdgeInsets.all(12),
      child: ExpansionTile(
        title: Text('${v.row.start.ddmmyyyy} – ${v.row.end.ddmmyyyy}'),
        subtitle: Text(complete
            ? 'Recogido ${sum(days.map((d) => d.cash!)).money()} · Dinero de Venta ${sum(days.map((d) => d.dineroVenta!)).money()}'
            : 'Datos incompletos (${v.row.status})'),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          head('Por día'),
          for (var i = 0; i < days.length; i++)
            kv('Día ${i + 1} (${days[i].date.ddmmyyyy})',
                days[i].complete ? '${days[i].cash!.money()} · ${days[i].dineroVenta!.money()}' : 'incompleto'),
          head('Gastos por concepto'),
          if (st.expensesByConcept.isEmpty) const Text('Sin gastos'),
          for (final e in st.expensesByConcept.entries) kv(e.key, e.value.money()),
          head('Reinversiones por producto'),
          if (st.reinvestmentsByProduct.isEmpty) const Text('Sin reinversiones'),
          for (final e in st.reinvestmentsByProduct.entries)
            kv('${e.value.qty.format()} ${names[e.key]}', e.value.amount.money()),
          head('Bajas (valoradas al precio de ese momento)'),
          if (st.lossesByProduct.isEmpty) const Text('Sin bajas'),
          for (final e in st.lossesByProduct.entries)
            kv('${e.value.qty.format()} ${names[e.key]}', e.value.value.money()),
          head('Diferencias no explicadas por movimientos registrados'),
          const Text('Conteo final − saldo teórico. No son ventas.', style: TextStyle(fontStyle: FontStyle.italic)),
          if (st.unexplained.isEmpty) const Text('Ninguna (o faltan conteos inicial/final)'),
          for (final e in st.unexplained.entries) kv(names[e.key] ?? e.key, e.value.format()),
          head('Cambios de precio'),
          if (changes.isEmpty) const Text('Ninguno'),
          for (final c in changes) Text(c),
        ],
      ),
    );
  }
}
