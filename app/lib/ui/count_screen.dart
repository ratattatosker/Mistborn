import 'package:control_core/control_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/repo.dart';
import 'common.dart';

/// Conteo físico inicial o final. Vacío = sin conteo (desconocido, no cero).
/// En el final se muestra el saldo teórico y la diferencia no explicada.
class CountScreen extends StatefulWidget {
  final Repo repo;
  final int cycleId;
  final String kind; // inicial | final
  const CountScreen(this.repo, this.cycleId, this.kind, {super.key});
  @override
  State<CountScreen> createState() => _CountScreenState();
}

class _CountScreenState extends State<CountScreen> {
  CycleView? cv;
  List<ProductRow> products = [];
  final ctl = <int, TextEditingController>{};
  final errors = <int, String>{};
  String q = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in ctl.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final v = await widget.repo.loadCycle(widget.cycleId);
    final ps = await widget.repo.products();
    final counts = widget.kind == 'final' ? v.cycle.finalCount : v.cycle.openingCount;
    // Los inactivos solo aparecen si tienen conteo.
    final shown = [for (final p in ps) if (p.active || counts.containsKey('${p.id}')) p];
    for (final p in shown) {
      ctl.putIfAbsent(p.id, () => TextEditingController(text: counts['${p.id}']?.format() ?? ''));
    }
    if (mounted) {
      setState(() {
        cv = v;
        products = shown;
      });
    }
  }

  Future<void> _save(ProductRow p) async {
    final text = ctl[p.id]!.text.trim();
    Dec? qty;
    if (text.isNotEmpty) {
      try {
        qty = Dec.parse(text);
      } on FormatException {
        setState(() => errors[p.id] = 'Número no válido');
        return;
      }
    }
    setState(() => errors.remove(p.id));
    if (await guard(context, () => widget.repo.setCount(widget.cycleId, p.id, widget.kind, qty))) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final v = cv;
    if (v == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final isFinal = widget.kind == 'final', closed = v.row.closed;
    final k = normalizeKey(q);
    final list = products.where((p) => normalizeKey(p.name).contains(k)).toList();
    return Scaffold(
      appBar: AppBar(title: Text('Inventario ${widget.kind}')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: TextField(
            decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Buscar'),
            onChanged: (s) => setState(() => q = s),
          ),
        ),
        if (!isFinal && v.row.previousId != null)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text('Heredado del conteo final del ciclo anterior.'),
          ),
        Expanded(
          child: ListView.builder(
            itemCount: list.length,
            itemBuilder: (_, i) {
              final p = list[i], id = '${p.id}';
              String? info;
              if (isFinal) {
                final th = Engine.theoreticalBalance(id, v.cycle.openingCount[id], v.cycle.shifts);
                final diff = Engine.unexplainedDifference(v.cycle.finalCount[id], th);
                info = th == null
                    ? 'Saldo teórico: sin conteo inicial'
                    : 'Saldo teórico según movimientos: ${th.format()}'
                        '${diff != null && !diff.isZero ? ' · diferencia no explicada: ${diff.format()}' : ''}';
              }
              return ListTile(
                title: Text(p.name),
                subtitle: info == null ? null : Text(info),
                trailing: SizedBox(
                  width: 110,
                  child: TextField(
                    controller: ctl[p.id],
                    enabled: !closed,
                    textAlign: TextAlign.end,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                    decoration: InputDecoration(hintText: 'sin contar', errorText: errors[p.id], isDense: true),
                    onSubmitted: (_) => _save(p),
                    onTapOutside: (_) {
                      FocusManager.instance.primaryFocus?.unfocus();
                      final saved = (isFinal ? v.cycle.finalCount : v.cycle.openingCount)[id]?.format() ?? '';
                      if (ctl[p.id]!.text.trim() != saved) _save(p);
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ]),
    );
  }
}
