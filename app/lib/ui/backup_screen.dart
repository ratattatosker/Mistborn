import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../data/backup.dart';
import '../data/repo.dart';
import 'common.dart';
import 'style.dart';

class BackupScreen extends StatefulWidget {
  final Repo repo;
  const BackupScreen(this.repo, {super.key});
  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  List<BackupInfo> ok = [];
  List<(File, String)> bad = [];
  bool loading = true;
  BackupService get bs => widget.repo.backups!;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final (o, b) = await bs.list();
    if (mounted) {
      setState(() {
        ok = o;
        bad = b;
        loading = false;
      });
    }
  }

  String _when(DateTime t) =>
      '${t.day.toString().padLeft(2, '0')}/${t.month.toString().padLeft(2, '0')}/${t.year} '
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _create() async {
    final reason = await askText(context, 'Nombre de la copia', initial: 'manual');
    if (reason == null || !mounted) return;
    await guard(context, () => bs.create(widget.repo.db, reason));
    await _load();
  }

  Future<void> _restore(BackupInfo b) async {
    final yes = await confirm(
        context,
        'Restaurar copia',
        'Se sustituirán TODOS los datos actuales por la copia del ${_when(b.at)} '
            '(${b.cycles} ciclos, ${b.products} productos).\n\n'
            'Antes se guardará automáticamente una copia de los datos actuales.',
        ok: 'Restaurar');
    if (!yes || !mounted) return;
    final done = await guard(context, () async => widget.repo.db = await bs.restore(widget.repo.db, b.file));
    if (done && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Copia restaurada')));
      Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  Future<void> _fromFile() async {
    final bytes = await pickBytes(context);
    if (bytes == null || !mounted) return;
    BackupInfo? info;
    final ok = await guard(context, () async => info = await bs.adopt(bytes));
    await _load();
    if (ok && mounted) await _restore(info!);
  }

  Future<void> _delete(File f) async {
    if (!await confirm(context, 'Borrar copia', p.basename(f.path), ok: 'Borrar')) return;
    if (!mounted) return;
    await guard(context, () => f.delete());
    await _load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Copias de seguridad')),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _create,
          icon: const Icon(Icons.backup_outlined),
          label: const Text('Copia ahora'),
        ),
        body: loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(padding: const EdgeInsets.only(bottom: 96), children: [
                const ListTile(
                  leading: Icon(Icons.info_outline),
                  subtitle: Text('Las copias se guardan dentro de la app. Compártelas (Drive, correo…) '
                      'para conservarlas si el móvil se pierde. Antes de cerrar, reabrir, importar o '
                      'restaurar se hace una copia automática.'),
                ),
                ListTile(
                  leading: const Icon(Icons.file_open_outlined),
                  title: const Text('Restaurar desde un archivo…'),
                  subtitle: const Text('Una copia guardada fuera (Drive, otro móvil…)'),
                  onTap: _fromFile,
                ),
                if (ok.isEmpty && bad.isEmpty) const ListTile(title: Text('Aún no hay copias.')),
                for (final b in ok)
                  ListTile(
                    leading: Icon(b.automatic ? Icons.schedule : Icons.save_outlined),
                    title: Text('${_when(b.at)}${b.reason.isEmpty ? '' : ' · ${b.reason}'}'),
                    subtitle: Text('${b.cycles} ciclos · ${b.products} productos · esquema v${b.version}'),
                    trailing: PopupMenuButton<String>(
                      onSelected: (a) => switch (a) {
                        'restore' => _restore(b),
                        'share' => shareFile(context, b.file),
                        _ => _delete(b.file),
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'restore', child: Text('Restaurar')),
                        PopupMenuItem(value: 'share', child: Text('Compartir')),
                        PopupMenuItem(value: 'delete', child: Text('Borrar')),
                      ],
                    ),
                  ),
                for (final (f, why) in bad)
                  ListTile(
                    leading: Icon(Icons.error_outline, color: context.pal.negative),
                    title: Text(p.basename(f.path)),
                    subtitle: Text('No se puede restaurar: $why'),
                    trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => _delete(f)),
                  ),
              ]),
      );
}
