import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'data/backup.dart';
import 'data/db.dart';
import 'data/repo.dart';
import 'ui/home.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dir = await getDatabasesPath();
  final path = p.join(dir, 'control_comercial.db');
  final db = await openAppDb(databaseFactory, path);
  runApp(ControlComercialApp(Repo(db, backups: BackupService(databaseFactory, path, p.join(dir, 'copias')))));
}

class ControlComercialApp extends StatelessWidget {
  final Repo repo;
  const ControlComercialApp(this.repo, {super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Control Comercial',
        theme: ThemeData(colorSchemeSeed: const Color(0xFF8E1B2E), useMaterial3: true),
        home: HomeScreen(repo),
      );
}
