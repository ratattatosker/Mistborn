import 'package:control_core/control_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/repo.dart';
import 'common.dart';

/// Importaciones de un ciclo: texto original y opción de deshacer.
class ImportsScreen extends StatefulWidget {
  final Repo repo;
  final int cycleId;
  const ImportsScreen(this.repo, this.cycleId, {super.key});
  @override
  State<ImportsScreen> createState() => _ImportsScreenState();
}

class _ImportsScreenState extends State<ImportsScreen> {
  List<ImportBatchRow>? rows;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final r = await widget.repo.imports(widget.cycleId);
    if (mounted) setState(() => rows = r);
  }

  String _dt(DateTime t) =>
      '${t.day}/${t.month}/${t.year} ${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _undo(ImportBatchRow b) async {
    if (!await confirm(context, 'Deshacer importación',
        'Se borrarán los ${b.records} datos que creó en ${b.shift.date.ddmmyyyy} ${b.shift.kind.label}. '
            'El efectivo y el trabajador vuelven a su valor anterior.',
        ok: 'Deshacer')) {
      return;
    }
    if (!mounted) return;
    await guard(context, () => widget.repo.undoImport(b.id));
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final r = rows;
    return Scaffold(
      appBar: AppBar(title: const Text('Importaciones')),
      body: r == null
          ? const Center(child: CircularProgressIndicator())
          : r.isEmpty
              ? const Center(child: Text('Ningún mensaje importado en este ciclo'))
              : ListView(children: [
                  for (final b in r)
                    ListTile(
                      title: Text('${b.shift.date.ddmmyyyy} ${b.shift.kind.label}${b.sender != null ? ' · ${b.sender}' : ''}'),
                      subtitle: Text('${b.records} datos · importado ${_dt(b.createdAt)}'
                          '${b.receivedAt != null ? ' · recibido ${_dt(b.receivedAt!)}' : ''}'),
                      onTap: () => showReport(context, 'Texto original', b.source),
                      trailing: IconButton(
                          tooltip: 'Deshacer', icon: const Icon(Icons.undo), onPressed: () => _undo(b)),
                    ),
                ]),
    );
  }
}

/// Equivalencias aprendidas: ver y borrar (12.6).
class AliasScreen extends StatefulWidget {
  final Repo repo;
  const AliasScreen(this.repo, {super.key});
  @override
  State<AliasScreen> createState() => _AliasScreenState();
}

class _AliasScreenState extends State<AliasScreen> {
  List<AliasRow>? rows;
  Map<String, String> names = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final a = await widget.repo.aliases();
    final ps = await widget.repo.products();
    if (mounted) {
      setState(() {
        rows = a;
        names = {for (final p in ps) '${p.id}': p.name};
      });
    }
  }

  String _target(AliasRow a) {
    if (a.kind == 'producto') return names[a.target] ?? 'producto ${a.target}';
    if (a.target == 'gasto') return 'Gasto';
    if (a.target.startsWith('nota:')) return 'Nota «${a.target.substring(5)}»';
    return conceptLabels[a.target] ?? a.target;
  }

  @override
  Widget build(BuildContext context) {
    final r = rows;
    return Scaffold(
      appBar: AppBar(title: const Text('Equivalencias aprendidas')),
      body: r == null
          ? const Center(child: CircularProgressIndicator())
          : r.isEmpty
              ? const Center(
                  child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Aún no hay equivalencias. Se guardan al resolver dudas de una importación.',
                      textAlign: TextAlign.center),
                ))
              : ListView(children: [
                  for (final a in r)
                    ListTile(
                      leading: Icon(a.kind == 'producto' ? Icons.inventory_2_outlined : Icons.label_outline),
                      title: Text('«${a.original}»'),
                      subtitle: Text('= ${_target(a)} · ${aliasScopeLabel(a.person, a.format)}'),
                      trailing: IconButton(
                        tooltip: 'Borrar',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          if (await confirm(context, 'Borrar equivalencia', '«${a.original}» = ${_target(a)}',
                              ok: 'Borrar')) {
                            await widget.repo.deleteAlias(a.id);
                            await _load();
                          }
                        },
                      ),
                    ),
                ]),
    );
  }
}
