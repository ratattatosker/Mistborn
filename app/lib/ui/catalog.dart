import 'package:control_core/control_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/repo.dart';
import 'common.dart';
import 'import_screen.dart';
import 'style.dart';

/// Catálogo: productos con su precio vigente. Todo se edita o se borra aquí.
class CatalogScreen extends StatefulWidget {
  final Repo repo;
  const CatalogScreen(this.repo, {super.key});
  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  List<(ProductRow, Dec)>? items;
  String q = '';
  Repo get repo => widget.repo;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final ps = await repo.products();
    final out = [for (final p in ps) (p, await repo.currentPrice(p.id))];
    if (mounted) setState(() => items = out);
  }

  Future<void> _run(Future<void> Function() f) async {
    await guard(context, f);
    await _load();
  }

  Future<void> _add() async {
    final name = await askText(context, 'Nombre del producto');
    if (name == null || name.isEmpty || !mounted) return;
    final price = await askNumber(context, 'Precio de $name');
    if (price != null) await _run(() => repo.addProduct(name, price));
  }

  Future<void> _edit(ProductRow p, Dec price) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700)), subtitle: Text(price.money())),
          const Divider(),
          ListTile(leading: const Icon(Icons.edit), title: const Text('Renombrar'), onTap: () => Navigator.pop(ctx, 'name')),
          ListTile(
            leading: const Icon(Icons.sell_outlined),
            title: const Text('Corregir precio'),
            subtitle: const Text('Cambia el precio actual desde que empezó y recalcula todo'),
            onTap: () => Navigator.pop(ctx, 'price'),
          ),
          ListTile(
            leading: const Icon(Icons.touch_app_outlined),
            title: const Text('Unidad de venta'),
            subtitle: Text('Un toque suma ${p.unit.format()}'),
            onTap: () => Navigator.pop(ctx, 'step'),
          ),
          ListTile(
            leading: Icon(p.active ? Icons.visibility_off_outlined : Icons.visibility_outlined),
            title: Text(p.active ? 'Ocultar' : 'Mostrar'),
            onTap: () => Navigator.pop(ctx, 'active'),
          ),
          ListTile(
            leading: Icon(Icons.delete_outline, color: context.pal.negative),
            title: Text('Borrar', style: TextStyle(color: context.pal.negative)),
            onTap: () => Navigator.pop(ctx, 'delete'),
          ),
        ]),
      ),
    );
    if (!mounted) return;
    switch (action) {
      case 'name':
        final n = await askText(context, 'Nuevo nombre', initial: p.name);
        if (n != null && n.isNotEmpty) await _run(() => repo.updateProduct(p.id, name: n));
      case 'price':
        final n = await askNumber(context, 'Precio correcto de ${p.name}',
            initial: price, hint: 'Para un precio nuevo desde hoy usa «Cambio de precio» en el turno');
        if (n != null) await _run(() => repo.correctPrice(p.id, n));
      case 'step':
        final n = await askNumber(context, 'Un toque suma…', initial: p.unit, hint: 'Cigarro suelto de una caja de 20: 0,05');
        if (n != null) {
          final one = n == Dec.int(1);
          await _run(() => repo.updateProduct(p.id, step: one ? null : n, clearStep: one));
        }
      case 'active':
        await _run(() => repo.updateProduct(p.id, active: !p.active));
      case 'delete':
        if (await confirm(context, 'Borrar ${p.name}',
            'Se borran también sus entradas, bajas, ventas, conteos y cambios de precio. Antes se guarda una copia automática.',
            ok: 'Borrar')) {
          await _run(() => repo.deleteProduct(p.id));
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = this.items;
    final k = normalizeKey(q);
    final list = (items ?? []).where((x) => normalizeKey(x.$1.name).contains(k)).toList();
    return Scaffold(
      appBar: AppBar(title: Text('Catálogo${items == null ? '' : ' (${items.length})'}'), actions: [
        TextButton.icon(
          icon: const Icon(Icons.upload_file),
          label: const Text('Importar'),
          onPressed: () async {
            await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => ImportScreen(repo, null)));
            await _load();
          },
        ),
      ]),
      floatingActionButton:
          FloatingActionButton.extended(onPressed: _add, icon: const Icon(Icons.add), label: const Text('Producto')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
          child: TextField(
            decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search, size: 20), hintText: 'Buscar', border: OutlineInputBorder()),
            onChanged: (v) => setState(() => q = v),
          ),
        ),
        Expanded(
          child: items == null
              ? const Center(child: CircularProgressIndicator())
              : list.isEmpty
                  ? const Center(child: Text('Sin productos. Añade uno o importa una lista.'))
                  : Card(
                      margin: const EdgeInsets.fromLTRB(8, 4, 8, 88),
                      child: ListView.separated(
                        itemCount: list.length,
                        separatorBuilder: (_, _) => const Divider(),
                        itemBuilder: (_, i) {
                          final (p, price) = list[i];
                          return ListTile(
                            minTileHeight: 52,
                            leading: ProductAvatar(p.name, size: 36),
                            title: Text(p.name, style: ts(16.5, FontWeight.w600, p.active ? null : context.pal.muted)),
                            subtitle: p.active && p.step == null
                                ? null
                                : Text([if (!p.active) 'oculto', if (p.step != null) 'toque = ${p.unit.format()}'].join(' · ')),
                            trailing: Text(price.money(), style: ts(16, FontWeight.w700)),
                            onTap: () => _edit(p, price),
                          );
                        },
                      ),
                    ),
        ),
      ]),
    );
  }
}
