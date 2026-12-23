import 'package:sqflite_common/sqlite_api.dart';

/// Esquema SQLite. Cada migración es una lista de sentencias; la versión de la
/// base es la posición en [_migrations]. Nunca editar una migración publicada:
/// añadir otra al final.
final _migrations = <List<String>>[
  [
    '''CREATE TABLE products(
      id INTEGER PRIMARY KEY,
      name TEXT NOT NULL,
      initial_price TEXT NOT NULL,
      active INTEGER NOT NULL DEFAULT 1,
      sort INTEGER NOT NULL DEFAULT 0)''',
    '''CREATE TABLE cycles(
      id INTEGER PRIMARY KEY,
      start_date TEXT NOT NULL,
      days INTEGER NOT NULL DEFAULT 3,
      status TEXT NOT NULL DEFAULT 'abierto'
        CHECK(status IN ('abierto','cerrado','reabierto')),
      previous_id INTEGER REFERENCES cycles(id),
      reopen_reason TEXT)''',
    '''CREATE TABLE shifts(
      id INTEGER PRIMARY KEY,
      cycle_id INTEGER NOT NULL REFERENCES cycles(id) ON DELETE CASCADE,
      date TEXT NOT NULL,
      kind INTEGER NOT NULL CHECK(kind IN (0,1)),
      worker TEXT,
      cash TEXT,
      no_activity INTEGER NOT NULL DEFAULT 0,
      UNIQUE(cycle_id, date, kind))''',
    // Un solo libro de movimientos de producto; el id da el orden del evento.
    '''CREATE TABLE movements(
      id INTEGER PRIMARY KEY,
      shift_id INTEGER NOT NULL REFERENCES shifts(id) ON DELETE CASCADE,
      type TEXT NOT NULL CHECK(type IN ('entrada','baja','reinversion','precio')),
      product_id INTEGER NOT NULL REFERENCES products(id),
      qty TEXT,
      amount TEXT,
      old_price TEXT,
      new_price TEXT,
      covered_by INTEGER REFERENCES movements(id) ON DELETE SET NULL,
      snapshot_confirmed INTEGER NOT NULL DEFAULT 1)''',
    '''CREATE TABLE expenses(
      id INTEGER PRIMARY KEY,
      shift_id INTEGER NOT NULL REFERENCES shifts(id) ON DELETE CASCADE,
      concept TEXT NOT NULL,
      amount TEXT NOT NULL)''',
    '''CREATE TABLE notes(
      id INTEGER PRIMARY KEY,
      shift_id INTEGER NOT NULL REFERENCES shifts(id) ON DELETE CASCADE,
      label TEXT NOT NULL,
      value TEXT NOT NULL,
      concept TEXT)''',
    '''CREATE TABLE counts(
      cycle_id INTEGER NOT NULL REFERENCES cycles(id) ON DELETE CASCADE,
      product_id INTEGER NOT NULL REFERENCES products(id),
      kind TEXT NOT NULL CHECK(kind IN ('inicial','final')),
      qty TEXT NOT NULL,
      PRIMARY KEY(cycle_id, product_id, kind))''',
    // Cada cierre guarda una revisión nueva; las anteriores se conservan.
    '''CREATE TABLE report_revisions(
      id INTEGER PRIMARY KEY,
      cycle_id INTEGER NOT NULL REFERENCES cycles(id) ON DELETE CASCADE,
      created_at TEXT NOT NULL,
      text TEXT NOT NULL)''',
    'CREATE INDEX movements_shift ON movements(shift_id)',
  ],
  // v2: importación de mensajes con procedencia, cifras declaradas y alias.
  [
    '''CREATE TABLE import_batches(
      id INTEGER PRIMARY KEY,
      created_at TEXT NOT NULL,
      source_hash TEXT NOT NULL,
      source_text TEXT NOT NULL,
      sender TEXT,
      received_at TEXT,
      shift_id INTEGER NOT NULL REFERENCES shifts(id) ON DELETE CASCADE,
      interpreter_version INTEGER NOT NULL,
      prev_cash TEXT,
      cash_set INTEGER NOT NULL DEFAULT 0,
      prev_worker TEXT,
      worker_set INTEGER NOT NULL DEFAULT 0)''',
    'CREATE INDEX import_batches_hash ON import_batches(source_hash)',
    '''CREATE TABLE reported_figures(
      id INTEGER PRIMARY KEY,
      shift_id INTEGER NOT NULL REFERENCES shifts(id) ON DELETE CASCADE,
      concept TEXT NOT NULL CHECK(concept IN ('dineroVenta','dineroRecogido')),
      scope TEXT NOT NULL CHECK(scope IN ('shift','day','cycle')),
      value TEXT NOT NULL,
      batch_id INTEGER REFERENCES import_batches(id) ON DELETE CASCADE,
      source_line INTEGER)''',
    '''CREATE TABLE aliases(
      id INTEGER PRIMARY KEY,
      kind TEXT NOT NULL CHECK(kind IN ('producto','concepto')),
      text_norm TEXT NOT NULL,
      original TEXT NOT NULL,
      target TEXT NOT NULL,
      created_at TEXT NOT NULL,
      UNIQUE(kind, text_norm))''',
    // Borrar un lote borra en cascada lo que creó (deshacer importación).
    for (final t in ['movements', 'expenses', 'notes']) ...[
      'ALTER TABLE $t ADD COLUMN batch_id INTEGER REFERENCES import_batches(id) ON DELETE CASCADE',
      'ALTER TABLE $t ADD COLUMN source_line INTEGER',
    ],
  ],
  // v3: equivalencias por persona ('' = global, para todo el negocio).
  [
    '''CREATE TABLE aliases_v3(
      id INTEGER PRIMARY KEY,
      kind TEXT NOT NULL CHECK(kind IN ('producto','concepto')),
      text_norm TEXT NOT NULL,
      original TEXT NOT NULL,
      target TEXT NOT NULL,
      created_at TEXT NOT NULL,
      person TEXT NOT NULL DEFAULT '',
      UNIQUE(kind, text_norm, person))''',
    'INSERT INTO aliases_v3(id, kind, text_norm, original, target, created_at) '
        'SELECT id, kind, text_norm, original, target, created_at FROM aliases',
    'DROP TABLE aliases',
    'ALTER TABLE aliases_v3 RENAME TO aliases',
  ],
  // v4: equivalencias por formato de mensaje ('' = cualquier formato).
  [
    '''CREATE TABLE aliases_v4(
      id INTEGER PRIMARY KEY,
      kind TEXT NOT NULL CHECK(kind IN ('producto','concepto')),
      text_norm TEXT NOT NULL,
      original TEXT NOT NULL,
      target TEXT NOT NULL,
      created_at TEXT NOT NULL,
      person TEXT NOT NULL DEFAULT '',
      format TEXT NOT NULL DEFAULT '',
      UNIQUE(kind, text_norm, person, format))''',
    'INSERT INTO aliases_v4(id, kind, text_norm, original, target, created_at, person) '
        'SELECT id, kind, text_norm, original, target, created_at, person FROM aliases',
    'DROP TABLE aliases',
    'ALTER TABLE aliases_v4 RENAME TO aliases',
  ],
  // v5 (D-11): ventas anotadas, paso de toque por producto y zonas de conteo.
  [
    'ALTER TABLE products ADD COLUMN step TEXT',
    '''CREATE TABLE sales(
      id INTEGER PRIMARY KEY,
      shift_id INTEGER NOT NULL REFERENCES shifts(id) ON DELETE CASCADE,
      product_id INTEGER NOT NULL REFERENCES products(id) ON DELETE CASCADE,
      qty TEXT NOT NULL,
      after_move INTEGER NOT NULL DEFAULT 0,
      UNIQUE(shift_id, product_id))''',
    for (final z in ['estante', 'exhibicion', 'venta', 'frio']) 'ALTER TABLE counts ADD COLUMN $z TEXT',
  ],
  // v6: ajustes de la app (apariencia, datos precargados).
  ['CREATE TABLE settings(key TEXT PRIMARY KEY, value TEXT NOT NULL)'],
  // v7: una zona sin escribir es NULL; '0' queda para el cero que se escribe.
  [for (final z in ['estante', 'exhibicion', 'venta', 'frio']) 'UPDATE counts SET $z = NULL WHERE CAST($z AS REAL) = 0'],
];

int get schemaVersion => _migrations.length;

/// [version] solo para pruebas de migración.
Future<Database> openAppDb(DatabaseFactory factory, String path, {int? version}) => factory.openDatabase(path,
    options: OpenDatabaseOptions(
      version: version ?? schemaVersion,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, v) => _migrate(db, 0, v),
      onUpgrade: _migrate,
    ));

Future<void> _migrate(Database db, int from, int to) async {
  for (var v = from; v < to; v++) {
    for (final sql in _migrations[v]) {
      await db.execute(sql);
    }
  }
}
