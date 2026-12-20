import 'package:control_core/control_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/repo.dart';
import 'backup_screen.dart';
import 'catalog.dart';
import 'common.dart';
import 'cycle_screen.dart';
import 'stats_screen.dart';

class HomeScreen extends StatefulWidget {
  final Repo repo;
  const HomeScreen(this.repo, {super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<CycleRow> cycles = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final c = await widget.repo.cycles();
    if (mounted) setState(() => cycles = c);
  }

  Future<void> _newCycle() async {
    final now = DateTime.now();
    final suggested = cycles.isEmpty
        ? DateTime(now.year, now.month, now.day)
        : () {
            final e = addDays(cycles.first.end, 1);
            return DateTime(e.year, e.month, e.day);
          }();
    final picked = await showDatePicker(
      context: context,
      helpText: 'Primer día del ciclo',
      initialDate: suggested,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    final start = CommercialDate(picked.year, picked.month, picked.day);
    final ok = await guard(context, () => widget.repo.createCycle(start));
    if (ok) await _load();
  }

  Future<void> _open(CycleRow c) => _push(CycleScreen(widget.repo, c.id));

  /// Recarga al volver: otra pantalla pudo cambiar los datos (o restaurar una copia).
  Future<void> _push(Widget w) async {
    await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => w));
    await _load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Control Comercial'), actions: [
          IconButton(
            tooltip: 'Catálogo',
            icon: const Icon(Icons.inventory_2_outlined),
            onPressed: () => _push(CatalogScreen(widget.repo)),
          ),
          IconButton(
            tooltip: 'Estadísticas',
            icon: const Icon(Icons.bar_chart),
            onPressed: () => _push(StatsScreen(widget.repo)),
          ),
          if (widget.repo.backups != null)
            IconButton(
              tooltip: 'Copias de seguridad',
              icon: const Icon(Icons.backup_outlined),
              onPressed: () => _push(BackupScreen(widget.repo)),
            ),
        ]),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _newCycle,
          icon: const Icon(Icons.add),
          label: const Text('Nuevo ciclo'),
        ),
        body: cycles.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Aún no hay ciclos.\nAñade productos en el catálogo y crea el primer ciclo.',
                      textAlign: TextAlign.center),
                ),
              )
            : ListView(children: [
                for (final c in cycles)
                  ListTile(
                    leading: Icon(c.closed ? Icons.lock_outline : Icons.edit_calendar_outlined),
                    title: Text('${c.start.ddmmyyyy} – ${c.end.ddmmyyyy}'),
                    subtitle: Text(c.status),
                    onTap: () => _open(c),
                  ),
              ]),
      );
}
