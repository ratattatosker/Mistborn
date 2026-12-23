import 'package:control_core/control_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/repo.dart';
import 'appearance_screen.dart';
import 'backup_screen.dart';
import 'catalog.dart';
import 'close_tab.dart';
import 'common.dart';
import 'history_screen.dart';
import 'icons.dart';
import 'imports_screen.dart';
import 'inventory_tab.dart';
import 'shift_tab.dart';
import 'stats_screen.dart';
import 'style.dart';

/// Pantalla de un ciclo con la barra Turnos · Inventario · Cierre (D-11).
/// Sin [cycleId] abre el ciclo más reciente.
class CycleShell extends StatefulWidget {
  final Repo repo;
  final int? cycleId;
  const CycleShell(this.repo, {super.key, this.cycleId});
  @override
  State<CycleShell> createState() => _CycleShellState();
}

class _CycleShellState extends State<CycleShell> {
  CycleView? v;
  bool loaded = false;
  int tab = 0;
  int? shiftId;
  int productCount = 0;
  Repo get repo => widget.repo;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final id = widget.cycleId ?? (await repo.cycles()).firstOrNull?.id;
    final x = id == null ? null : await repo.loadCycle(id);
    final n = (await repo.products()).length;
    if (!mounted) return;
    setState(() {
      v = x;
      loaded = true;
      productCount = n;
      if (x != null && (shiftId == null || !x.shifts.any((s) => s.id == shiftId))) shiftId = _defaultShift(x);
    });
  }

  /// El primer turno sin efectivo; si todos lo tienen, el último.
  int _defaultShift(CycleView x) =>
      (x.shifts.where((s) => !s.shift.isRecorded).firstOrNull ?? x.shifts.last).id;

  Future<void> _go(Widget w) async {
    await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => w));
    await _load();
  }

  Future<void> _newCycle() async {
    final id = await createCycleFlow(context, repo);
    if (id != null) await _load();
  }

  @override
  Widget build(BuildContext context) {
    if (!loaded) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final v = this.v;
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 50,
        title: v == null
            ? const Text('Control Comercial')
            : Row(children: [
                Flexible(child: Text('Ciclo ${v.row.start.ddmmyyyy.substring(0, 5)} – ${v.row.end.ddmmyyyy.substring(0, 5)}')),
                const SizedBox(width: 10),
                Text(v.row.closed ? 'Cerrado' : 'Abierto',
                    style: ts(15, FontWeight.w600, v.row.closed ? context.pal.muted : context.pal.positive)),
              ]),
      ),
      drawer: _menu(),
      bottomNavigationBar: v == null
          ? null
          : NavigationBar(
              selectedIndex: tab,
              onDestinationSelected: (i) {
                setState(() => tab = i);
                _load();
              },
              destinations: const [
                NavigationDestination(icon: Icon(Ic.sunMoon), label: 'Turnos'),
                NavigationDestination(icon: Icon(Ic.boxes), label: 'Inventario'),
                NavigationDestination(icon: Icon(Ic.clipboardCheck), label: 'Cierre'),
              ],
            ),
      body: v == null
          ? _empty()
          : switch (tab) {
              0 => ShiftTab(repo, v, shiftId!, onSelect: (id) => setState(() => shiftId = id), reload: _load),
              1 => InventoryTab(repo, v, reload: _load),
              _ => CloseTab(repo, v, reload: _load),
            },
    );
  }

  Widget _empty() => ListView(padding: const EdgeInsets.only(top: 12), children: [
        Panel('Empezar', children: [
          Text(productCount == 0
              ? 'Primero añade o importa los productos del catálogo; luego abre el primer ciclo.'
              : '$productCount productos en el catálogo. Abre el primer ciclo.'),
          const SizedBox(height: 12),
          OutlinedButton.icon(
              icon: const Icon(Ic.tag), label: const Text('Catálogo'), onPressed: () => _go(CatalogScreen(repo))),
          const SizedBox(height: 8),
          FilledButton.icon(icon: const Icon(Icons.add), label: const Text('Abrir ciclo'), onPressed: _newCycle),
        ]),
      ]);

  Widget _menu() {
    Widget card(IconData icon, String title, String sub, Widget screen) => Card(
          child: ListTile(
            leading: CircleAvatar(backgroundColor: context.pal.tile, child: Icon(icon, size: 22, color: context.pal.ink)),
            title: Text(title, style: ts(17, FontWeight.w700)),
            subtitle: Text(sub, style: ts(14, FontWeight.w500, context.pal.muted)),
            onTap: () {
              Navigator.pop(context);
              _go(screen);
            },
          ),
        );
    return Drawer(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        child: ListView(children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Text('Control Comercial', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          ),
          card(Ic.history, 'Histórico', 'Todos los ciclos, abrir uno nuevo o borrar', HistoryScreen(repo)),
          card(Ic.tag, 'Catálogo', '$productCount productos · precios e importar', CatalogScreen(repo)),
          card(Ic.chart, 'Estadísticas', 'Dinero, gastos, bajas y diferencias', StatsScreen(repo)),
          if (v != null) card(Ic.inbox, 'Importaciones', 'Mensajes importados en este ciclo', ImportsScreen(repo, v!.row.id)),
          card(Ic.languages, 'Equivalencias', 'Lo que la app aprendió de los mensajes', AliasScreen(repo)),
          if (repo.backups != null) card(Ic.backup, 'Copias de seguridad', 'Crear, compartir y restaurar', BackupScreen(repo)),
          card(Ic.palette, 'Apariencia', 'Temas, colores y tamaño de letra', AppearanceScreen(repo)),
        ]),
      ),
    );
  }
}

/// Pide la fecha y crea un ciclo. Devuelve su id.
Future<int?> createCycleFlow(BuildContext context, Repo repo) async {
  final cycles = await repo.cycles();
  if (!context.mounted) return null;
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
  if (picked == null || !context.mounted) return null;
  int? id;
  await guard(context, () async => id = await repo.createCycle(CommercialDate(picked.year, picked.month, picked.day)));
  return id;
}
