import 'package:control_core/control_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/repo.dart';
import 'common.dart';
import 'style.dart';

/// Importa un inventario pegado como "precio - producto - cantidad" o un
/// catálogo como "precio - producto" (D-11). Sin [cycleId], solo catálogo.
/// Nada se guarda hasta confirmar la vista previa; la confirmación es una
/// sola transacción.
class ImportScreen extends StatefulWidget {
  final Repo repo;
  final int? cycleId;
  final String kind;
  const ImportScreen(this.repo, this.cycleId, {super.key, this.kind = 'inicial'});
  @override
  State<ImportScreen> createState() => _ImportScreenState();
}

class _Row {
  final ParsedCountLine line;
  final int? productId; // null = producto nuevo
  final String? warning;
  bool include;
  _Row(this.line, this.productId, this.warning) : include = line.ok && warning == null;
}

class _ImportScreenState extends State<ImportScreen> {
  final text = TextEditingController();
  late String kind = widget.kind;
  List<_Row>? rows;
  bool get catalogOnly => widget.cycleId == null;

  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  Future<void> _review() async {
    final parsed = parseCountText(text.text);
    final ps = await widget.repo.products();
    final catalog = [for (final p in ps) (id: '${p.id}', name: p.name, price: await widget.repo.currentPrice(p.id))];
    final v = catalogOnly ? null : await widget.repo.loadCycle(widget.cycleId!);
    final current = v == null ? const <String, Dec>{} : kind == 'final' ? v.cycle.finalCount : v.cycle.openingCount;
    final seen = <String>{};
    final out = <_Row>[];
    for (final l in parsed) {
      if (!l.ok) {
        out.add(_Row(l, null, 'No se entiende la línea'));
        continue;
      }
      final id = matchProduct(l, catalog);
      String? warn;
      if (id != null && !seen.add(id)) {
        warn = 'Producto repetido en el texto';
      } else if (id == null) {
        final same = catalog.where((c) => normalizeKey(c.name) == normalizeKey(l.name!)).toList();
        if (same.isNotEmpty) {
          warn = 'Ya existe con precio ${same.map((c) => c.price.money()).join(', ')}: '
              '¿producto distinto o cambio de precio?';
        }
      } else if (catalogOnly) {
        warn = 'Ya está en el catálogo';
      } else if (l.qty != null && current[id] != null && !current[id]!.isZero && current[id] != l.qty) {
        warn = 'Sustituye el conteo actual (${current[id]!.format()})';
      }
      out.add(_Row(l, id == null ? null : int.parse(id), warn));
    }
    if (mounted) setState(() => rows = out);
  }

  Future<void> _confirm() async {
    final chosen = rows!.where((r) => r.include && r.line.ok).toList();
    if (chosen.isEmpty) return;
    final news = chosen.where((r) => r.productId == null).length;
    final skipped = rows!.length - chosen.length;
    final yes = await confirm(
        context,
        'Importar',
        catalogOnly
            ? '${chosen.length} productos al catálogo.'
            : '${chosen.where((r) => r.line.qty != null).length} conteos de inventario $kind'
            '${news > 0 ? ', $news productos nuevos' : ''}.'
            '${skipped > 0 ? '\n$skipped líneas no se importan.' : ''}',
        ok: 'Importar');
    if (!yes || !mounted) return;
    final ok = await guard(
        context,
        () => widget.repo.importCounts(widget.cycleId, kind, [
              for (final r in chosen)
                (productId: r.productId, name: r.line.name!, price: r.line.price!, qty: catalogOnly ? null : r.line.qty)
            ]));
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final rows = this.rows;
    return Scaffold(
      appBar: AppBar(
          title: Text(rows == null ? (catalogOnly ? 'Importar catálogo' : 'Importar inventario') : 'Revisar importación')),
      body: rows == null ? _input() : _preview(rows),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: rows == null
              ? FilledButton(onPressed: _review, child: const Text('Revisar'))
              : Row(children: [
                  Expanded(
                      child: OutlinedButton(
                          onPressed: () => setState(() => this.rows = null), child: const Text('Volver'))),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: rows.any((r) => r.include) ? _confirm : null,
                      child: Text('Importar ${rows.where((r) => r.include).length}'),
                    ),
                  ),
                ]),
        ),
      ),
    );
  }

  Widget _input() => ListView(padding: const EdgeInsets.all(12), children: [
        if (!catalogOnly) SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'inicial', label: Text('Inventario inicial')),
            ButtonSegment(value: 'final', label: Text('Inventario final')),
          ],
          selected: {kind},
          onSelectionChanged: (s) => setState(() => kind = s.first),
        ),
        const SizedBox(height: 12),
        const Text('Pega una línea por producto: «precio - producto - cantidad» o solo «precio - producto».\n'
            'Ejemplos:\n800 - Cigarro Criollo de Caja - 23,55\n120 - Raspadura\n'
            'También sirve el CSV que exporta la app (precio;producto;cantidad).'),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.file_open_outlined),
          label: const Text('Abrir archivo (TXT o CSV)'),
          onPressed: () async {
            final t = await pickTextFile(context);
            if (t != null) setState(() => text.text = t);
          },
        ),
        const SizedBox(height: 8),
        TextField(
          controller: text,
          maxLines: 18,
          decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'Pega aquí el inventario'),
        ),
      ]);

  Widget _preview(List<_Row> rows) => ListView.builder(
        itemCount: rows.length,
        itemBuilder: (_, i) {
          final r = rows[i], l = r.line;
          return CheckboxListTile(
            value: r.include,
            onChanged: l.ok ? (b) => setState(() => r.include = b!) : null,
            title: Text(l.ok
                ? '${l.qty == null || catalogOnly ? '' : '${l.qty!.format()} · '}${l.name} · ${l.price!.money()}'
                : 'Línea ${l.lineNo}: ${l.raw}'),
            subtitle: Text(
              r.warning ?? (r.productId == null ? 'Producto nuevo' : 'Producto existente'),
              style: TextStyle(color: r.warning != null ? context.pal.gasto : null),
            ),
          );
        },
      );
}
