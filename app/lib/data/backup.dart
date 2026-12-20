import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite_common/sqlite_api.dart';

import 'db.dart';

class BackupInfo {
  final File file;
  final DateTime at;
  final String reason;
  final int version, cycles, products;
  const BackupInfo(this.file, this.at, this.reason, this.version, this.cycles, this.products);
  bool get automatic => p.basename(file.path).startsWith('auto_');
}

const _tables = ['products', 'cycles', 'shifts', 'movements', 'expenses', 'notes', 'counts', 'report_revisions'];

/// Copias completas de la base en una carpeta privada de la app.
/// Restaurar valida la copia, guarda antes una copia de la base activa y
/// solo entonces la sustituye.
class BackupService {
  final DatabaseFactory factory;
  final String dbPath, dir;
  final int keepAutomatic;
  BackupService(this.factory, this.dbPath, this.dir, {this.keepAutomatic = 20});

  static String _stamp(DateTime t) =>
      t.toIso8601String().substring(0, 19).replaceAll(':', '-');

  static String _slug(String s) {
    final x = s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-|-$'), '');
    return x.isEmpty ? 'copia' : x;
  }

  /// Copia la base activa. [automatic]: copia previa a una operación de alto
  /// impacto; se conservan solo las [keepAutomatic] más recientes.
  Future<File> create(Database db, String reason, {bool automatic = false}) async {
    await Directory(dir).create(recursive: true);
    // Vuelca el WAL al fichero principal para que la copia sea completa.
    await db.rawQuery('PRAGMA wal_checkpoint(TRUNCATE)');
    var name = '${automatic ? 'auto' : 'manual'}_${_stamp(DateTime.now())}_${_slug(reason)}.db';
    var n = 1;
    while (await File(p.join(dir, name)).exists()) {
      name = name.replaceFirst(RegExp(r'(_\d+)?\.db$'), '_${n++}.db');
    }
    final f = await File(dbPath).copy(p.join(dir, name));
    if (automatic) await _prune();
    return f;
  }

  Future<void> _prune() async {
    final autos = (await _files()).where((f) => p.basename(f.path).startsWith('auto_')).toList();
    for (final f in autos.skip(keepAutomatic)) {
      await f.delete();
    }
  }

  /// Ficheros de copia, el más reciente primero.
  Future<List<File>> _files() async {
    final d = Directory(dir);
    if (!await d.exists()) return [];
    final fs = await d.list().where((e) => e is File && e.path.endsWith('.db')).cast<File>().toList();
    fs.sort((a, b) => p.basename(b.path).substring(p.basename(b.path).indexOf('_'))
        .compareTo(p.basename(a.path).substring(p.basename(a.path).indexOf('_'))));
    return fs;
  }

  /// Copias válidas con su resumen; las dañadas se devuelven aparte.
  Future<(List<BackupInfo>, List<(File, String)>)> list() async {
    final ok = <BackupInfo>[], bad = <(File, String)>[];
    for (final f in await _files()) {
      try {
        ok.add(await validate(f));
      } catch (e) {
        bad.add((f, e is StateError ? e.message : '$e'));
      }
    }
    return (ok, bad);
  }

  /// Comprueba integridad, claves foráneas, versión y tablas. Lanza
  /// [StateError] con el motivo si la copia no sirve.
  Future<BackupInfo> validate(File f) async {
    final db = await factory.openDatabase(f.path, options: OpenDatabaseOptions(readOnly: true));
    try {
      final integrity = await db.rawQuery('PRAGMA integrity_check');
      if (integrity.first.values.first != 'ok') throw StateError('Copia dañada: ${integrity.first.values.first}');
      final version = (await db.rawQuery('PRAGMA user_version')).first.values.first as int;
      if (version < 1 || version > schemaVersion) {
        throw StateError('Versión de esquema $version no compatible (esta app usa $schemaVersion).');
      }
      final names = {
        for (final r in await db.rawQuery("SELECT name FROM sqlite_master WHERE type = 'table'")) r['name'] as String
      };
      final missing = _tables.where((t) => !names.contains(t)).toList();
      if (missing.isNotEmpty) throw StateError('Faltan tablas: ${missing.join(', ')}');
      if ((await db.rawQuery('PRAGMA foreign_key_check')).isNotEmpty) {
        throw StateError('La copia tiene referencias rotas.');
      }
      final cycles = (await db.rawQuery('SELECT COUNT(*) AS n FROM cycles')).first['n'] as int;
      final products = (await db.rawQuery('SELECT COUNT(*) AS n FROM products')).first['n'] as int;
      final base = p.basenameWithoutExtension(f.path).split('_');
      final at = base.length >= 2 ? DateTime.tryParse(_unstamp(base[1])) : null;
      return BackupInfo(f, at ?? (await f.lastModified()), base.length >= 3 ? base.sublist(2).join(' ') : '',
          version, cycles, products);
    } finally {
      await db.close();
    }
  }

  static String _unstamp(String s) {
    final i = s.indexOf('T');
    return i < 0 ? s : '${s.substring(0, i)}T${s.substring(i + 1).replaceAll('-', ':')}';
  }

  /// Copia a la carpeta de copias un fichero traído de fuera (otro móvil,
  /// Drive…) y lo valida. Si no es una copia válida, se borra y se avisa.
  Future<BackupInfo> adopt(List<int> bytes) async {
    await Directory(dir).create(recursive: true);
    final f = File(p.join(dir, 'manual_${_stamp(DateTime.now())}_desde-archivo.db'));
    await f.writeAsBytes(bytes, flush: true);
    try {
      return await validate(f);
    } catch (_) {
      await f.delete();
      rethrow;
    }
  }

  /// Sustituye la base activa por [f]. Devuelve la base nueva ya abierta y
  /// migrada. Si algo falla antes de copiar, la base activa sigue intacta.
  Future<Database> restore(Database active, File f) async {
    await validate(f);
    await create(active, 'antes de restaurar', automatic: true);
    await active.close();
    for (final ext in ['-wal', '-shm', '-journal']) {
      final x = File('$dbPath$ext');
      if (await x.exists()) await x.delete();
    }
    await f.copy(dbPath);
    return openAppDb(factory, dbPath);
  }
}
