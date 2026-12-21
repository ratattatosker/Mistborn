import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'data/backup.dart';
import 'data/db.dart';
import 'data/repo.dart';
import 'data/seed.dart';
import 'ui/shell.dart';
import 'ui/style.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dir = await getDatabasesPath();
  final path = p.join(dir, 'control_comercial.db');
  final db = await openAppDb(databaseFactory, path);
  final repo = Repo(db, backups: BackupService(databaseFactory, path, p.join(dir, 'copias')));
  await seedIfEmpty(repo);
  look.value = Look.decode(await repo.setting('look'));
  runApp(ControlComercialApp(repo));
}

class ControlComercialApp extends StatelessWidget {
  final Repo repo;
  const ControlComercialApp(this.repo, {super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Look>(
        valueListenable: look,
        builder: (_, l, _) => MaterialApp(
          title: 'Control Comercial',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(l),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(l.textScale)),
            child: child!,
          ),
          home: CycleShell(repo),
        ),
      );
}
