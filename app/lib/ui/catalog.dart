import 'package:control_core/control_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/repo.dart';
import 'common.dart';
import 'imports_screen.dart';

class CatalogScreen extends StatefulWidget {
  final Repo repo;
  const CatalogScreen(this.repo, {super.key});
  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  List<(ProductRow, Dec)> items = [];
  String q = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final ps = await widget.repo.products();
    final out = [for (final p in ps) (p, await widget.repo.currentPrice(p.id))];
    if (mounted) setState(() => items = out);
  }

  Future<void> _add() async {
    final name = await askText(context, 'Nombre del producto');
    if (name == null || name.isEmpty || !mounted) return;
    final price = await askNumber(context, 'Precio de $name');
    if (price == null || !mounted) return;
    if (await guard(context, () => widget.repo.addProduct(name, price))) await _load();
  }

  Future<void> _edit(ProductRow p) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
              leading: const Icon(Icons.edit), title: const Text('Renombrar'), onTap: () => Navigator.pop(ctx, 'name')),
          ListTile(
            leading: Icon(p.active ? Icons.visibility_off : Icons.visibility),
            title: Text(p.active ? 'Desactivar (conserva su historia)' : 'Activar'),
            onTap: () => Navigator.pop(ctx, 'active'),
          ),
          const ListTile(
            leading: Icon(Icons.info_outline),
            subtitle: Text('El precio se cambia desde un turno, para que quede en el historial.'),
          ),
        ]),
      ),
    );
    if (!mounted) return;
    if (action == 'name') {
      final n = await askText(context, 'Nuevo nombre', initial: p.name);
      if (n == null || n.isEmpty || !mounted) return;
      await guard(context, () => widget.repo.updateProduct(p.id, name: n));
    } else if (action == 'active') {
      await guard(context, () => widget.repo.updateProduct(p.id, active: !p.active));
    }
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final k = normalizeKey(q);
    final list = items.where((x) => normalizeKey(x.$1.name).contains(k)).toList();
    return Scaffold(
      appBar: AppBar(title: Text('Catálogo (${items.length})'), actions: [
        IconButton(
          tooltip: 'Equivalencias aprendidas',
          icon: const Icon(Icons.translate),
          onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => AliasScreen(widget.repo))),
        ),
      ]),
      floatingActionButton: FloatingActionButton(onPressed: _add, tooltip: 'Añadir producto', child: const Icon(Icons.add)),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: TextField(
            decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Buscar'),
            onChanged: (v) => setState(() => q = v),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: list.length,
            itemBuilder: (_, i) {
              final (p, price) = list[i];
              return ListTile(
                title: Text(p.name, style: p.active ? null : const TextStyle(color: Colors.grey)),
                subtitle: p.active ? null : const Text('inactivo'),
                trailing: Text(price.money()),
                onTap: () => _edit(p),
              );
            },
          ),
        ),
      ]),
    );
  }
}
