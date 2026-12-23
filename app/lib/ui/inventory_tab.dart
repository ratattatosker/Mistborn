import 'package:control_core/control_core.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/repo.dart';
import 'catalog.dart';
import 'common.dart';
import 'import_screen.dart';
import 'style.dart';

/// Inventario: tabla por zonas (inicial y final) y cuadre del ciclo.
class InventoryTab extends StatefulWidget {
  final Repo repo;
  final CycleView v;
  final Future<void> Function() reload;
  const InventoryTab(this.repo, this.v, {super.key, required this.reload});
  @override
  State<InventoryTab> createState() => _InventoryTabState();
}

class _InventoryTabState extends State<InventoryTab> {
  String kind = 'final';
  String q = '';
  CycleView get v => widget.v;

  Future<void> _go(Widget w) async {
    await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => w));
    await widget.reload();
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 4, 4),
          child: Row(children: [
            Expanded(
              child: SegmentedButton<String>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 'inicial', label: Text('Inicial')),
                  ButtonSegment(value: 'final', label: Text('Final')),
                  ButtonSegment(value: 'cuadre', label: Text('Cuadre')),
                ],
                selected: {kind},
                onSelectionChanged: (s) async {
                  await widget.reload();
                  setState(() => kind = s.first);
                },
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (a) => switch (a) {
                'import' => _go(ImportScreen(widget.repo, v.row.id, kind: kind == 'inicial' ? 'inicial' : 'final')),
                'catalog' => _go(CatalogScreen(widget.repo)),
                _ => shareText(context, 'inventario_final_${dateKey(v.row.start)}.csv', finalInventoryCsv(v.cycle, v.products)),
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'import', child: Text('Importar inventario (texto)')),
                PopupMenuItem(value: 'catalog', child: Text('Catálogo')),
                PopupMenuItem(value: 'csv', child: Text('Exportar inventario final (CSV)')),
              ],
            ),
          ]),
        ),
        Expanded(child: kind == 'cuadre' ? _balance() : _table()),
      ]);

  // ---------- Tabla por zonas ----------

  Widget _table() {
    final counts = kind == 'final' ? v.cycle.finalCount : v.cycle.openingCount;
    final zonesOf = v.zoneCounts[kind] ?? const {};
    final k = normalizeKey(q);
    final list = v.products.where((p) => k.isEmpty || normalizeKey(p.name).contains(k)).toList();
    final linked = kind == 'inicial' && v.row.previousId != null;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
        child: TextField(
          decoration: const InputDecoration(prefixIcon: Icon(Icons.search, size: 20), hintText: 'Buscar producto', border: OutlineInputBorder()),
          onChanged: (x) => setState(() => q = x),
        ),
      ),
      if (linked)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 4),
          child: Text('Es el inventario final del ciclo anterior: cambiarlo aquí también lo cambia allí.',
              style: TextStyle(fontSize: 12, color: context.pal.muted)),
        ),
      Card(
        margin: const EdgeInsets.fromLTRB(8, 4, 8, 0),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: _row(
            Text('Producto', style: _head(context)),
            [for (final z in ['Est.', 'Exh.', 'Venta', 'Frío']) Text(z, style: _head(context), textAlign: TextAlign.center)],
            Text('Total', style: _head(context), textAlign: TextAlign.right),
          ),
        ),
      ),
      Expanded(
        child: list.isEmpty
            ? const Center(child: Text('Sin productos: añádelos en el Catálogo.'))
            : Card(
                margin: const EdgeInsets.fromLTRB(8, 4, 8, 8),
                child: ListView.separated(
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (_, i) => _CountRow(
                    key: ValueKey('$kind-${list[i].id}'),
                    repo: widget.repo,
                    cycleId: v.row.id,
                    kind: kind,
                    product: list[i],
                    price: Engine.closingPrice(list[i], v.cycle),
                    total: counts[list[i].id],
                    zones: zonesOf[list[i].id],
                    reload: widget.reload,
                  ),
                ),
              ),
      ),
    ]);
  }

  // ---------- Cuadre ----------

  Widget _balance() {
    if (v.cycle.finalCount.isEmpty) {
      return ListView(children: const [
        Panel('Cuadre del ciclo', children: [
          Text('Cuenta el inventario final para ver qué salió de cada producto y cuánto dinero debería haber.'),
        ]),
      ]);
    }
    final b = CycleBalance.of(v.cycle, v.products);
    final lines = [...b.lines]..sort((a, b) => b.money.compareTo(a.money));
    final unnoted = lines.where((l) => !l.unnoted.isZero).toList();
    return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
      Panel('Cuadre del ciclo', children: [
        Gauge(b.difference, b.dineroVenta),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: Figure('Según inventario', b.expected.money(), big: true)),
          Expanded(child: Figure('Dinero de Venta', b.dineroVenta.money(), big: true)),
        ]),
        if (b.shiftsWithoutCash > 0)
          Text('${b.shiftsWithoutCash} turno(s) sin efectivo: el Dinero de Venta está incompleto.',
              style: TextStyle(color: context.pal.negative)),
        if (lines.any((l) => l.estimated))
          Text('Algún cambio de precio no tiene el conteo de ese momento: parte del cálculo es estimado.',
              style: TextStyle(fontSize: 12, color: context.pal.muted)),
      ]),
      TopProducts(lines),
      if (unnoted.isNotEmpty)
        Panel('Salió sin anotar', children: [
          for (final l in unnoted)
            KV(l.product.name, qtyLabel(l.unnoted, l.product.unit), color: l.unnoted.isNegative ? context.pal.negative : null),
        ]),
      Panel('Por producto', padding: const EdgeInsets.fromLTRB(4, 0, 4, 8), children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columnSpacing: 14,
            horizontalMargin: 8,
            headingRowHeight: 36,
            dataRowMinHeight: 36,
            dataRowMaxHeight: 48,
            columns: [
              const DataColumn(label: Text('Producto')),
              for (final h in ['Inicial', 'Entr.', 'Bajas', 'Final', 'Salió', 'Anotado', 'Dinero']) DataColumn(label: Text(h), numeric: true),
            ],
            rows: [
              for (final l in lines)
                DataRow(cells: [
                  DataCell(ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 140),
                      child: Text(l.product.name, maxLines: 2, overflow: TextOverflow.ellipsis))),
                  for (final x in [l.opening, l.ins, l.losses, l.closing, l.sold, l.noted]) DataCell(Text(x.format())),
                  DataCell(Text(l.money.money())),
                ]),
            ],
          ),
        ),
      ]),
    ]);
  }
}

TextStyle _head(BuildContext c) => TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: c.pal.muted);
const _zoneW = 50.0, _totalW = 56.0;

Widget _row(Widget name, List<Widget> zoneCells, Widget total) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(children: [
        Expanded(child: name),
        for (final c in zoneCells) SizedBox(width: _zoneW, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 2), child: c)),
        SizedBox(width: _totalW, child: total),
      ]),
    );

/// Fila editable. Cada celda se guarda sola y al momento; el Total es el de la
/// base, así que solo cambia cuando el dato ya está guardado.
class _CountRow extends StatefulWidget {
  final Repo repo;
  final int cycleId;
  final String kind;
  final Product product;
  final Dec price;
  final Dec? total;
  final List<Dec?>? zones;
  final Future<void> Function() reload;
  const _CountRow(
      {super.key, required this.repo, required this.cycleId, required this.kind, required this.product, required this.price, this.total, this.zones, required this.reload});
  @override
  State<_CountRow> createState() => _CountRowState();
}

class _CountRowState extends State<_CountRow> {
  final focus = FocusNode(skipTraversal: true, canRequestFocus: false);
  late final ctl = [for (final t in _texts()) TextEditingController(text: t)];

  List<String> _texts() => [for (var i = 0; i < zones.length; i++) widget.zones?[i]?.format() ?? ''];

  /// Lo guardado manda, salvo en la fila que se está escribiendo.
  @override
  void didUpdateWidget(_CountRow old) {
    super.didUpdateWidget(old);
    if (focus.hasFocus) return;
    for (final (i, t) in _texts().indexed) {
      if (ctl[i].text != t) ctl[i].text = t;
    }
  }

  @override
  void dispose() {
    focus.dispose();
    for (final c in ctl) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save(int zone) async {
    final w = widget, t = ctl[zone].text;
    final v = t.contains(RegExp(r'\d')) ? Dec.parse(t) : null;
    await guard(context, () => w.repo.setZone(w.cycleId, int.parse(w.product.id), w.kind, zone, v));
    await w.reload();
  }

  @override
  Widget build(BuildContext context) => Focus(
        focusNode: focus,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: _row(
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.product.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, height: 1.15)),
              Text(widget.price.money(), style: TextStyle(fontSize: 11, color: context.pal.muted)),
            ]),
            [
              for (final (i, c) in ctl.indexed)
                TextField(
                  controller: c,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14, fontFeatures: tabular),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*[.,]?\d*'))], // un solo separador
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.symmetric(vertical: 8),
                    border: OutlineInputBorder(),
                    hintText: '·',
                  ),
                  onChanged: (_) => _save(i),
                ),
            ],
            Text(widget.total?.format() ?? '—',
                textAlign: TextAlign.right,
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    fontFeatures: tabular,
                    color: widget.total?.isZero ?? true ? context.pal.muted : null)),
          ),
        ),
      );
}

/// Los productos que más dinero movieron en el ciclo (según inventario).
class TopProducts extends StatelessWidget {
  final List<InventoryLine> lines;
  const TopProducts(this.lines, {super.key});

  @override
  Widget build(BuildContext context) {
    final top = ([...lines]..sort((a, b) => b.money.compareTo(a.money))).where((l) => !l.money.isZero && !l.money.isNegative).take(8);
    if (top.isEmpty) return const SizedBox.shrink();
    return Panel('Top productos', children: [
      HBars([
        for (final l in top)
          (ProductAvatar(l.product.name, size: 30), '${l.product.name} · ${qtyLabel(l.sold, l.product.unit)}', l.money.money(), toDouble(l.money)),
      ]),
    ]);
  }
}
