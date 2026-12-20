// Anexo A de la especificación: ciclo 08–10/12/2026 reproducido tal cual.
import 'package:control_core/control_core.dart';
import 'package:test/test.dart';

Dec d(String s) => Dec.parse(s);

// A.7: precio al cierre | producto | cantidad final (orden del anexo).
const _a7 = '''
50|Caramelo de 50|74
30|Caramelos Alokados|173
50|Caramelos de Leche|0
400|Caramelos en Paquetes|16
30|Caramelos Un Gustazo|296
900|Cerveza Mayabe|0
50|Chicle|52
100|Chicle Americano|41
50|Chicle con Calcomanía|98
100|Chupa Chupa XXL|84
50|Chupa de 50|63
800|Cigarro Criollo de Caja|23,55
1600|Cigarro Englishman|0
1100|Cigarro H.U. Sin Filtro|18,30
150|Crema de leche|0
750|Energizante Tigon|36
200|Galletas Borbom|13
300|Galletas Creme|7
550|Galletas María Medianas|30
150|Galletas María Mini|20
250|Galletas Milk|5
200|Galletas Mini Soda|0
160|Huevo Sorpresas|31
20|Jabita de Nailon|30
850|Malta Guajira|9
70|Mantecados|19
260|Mentiplus Freegels|95
60|Merenguito|23
40|Moneda de Chocolate|88
50|Nayara|0
900|Néctar|1
800|Parranda Chiquita|14
900|Parranda Mediana|17
220|Pastel de Guayaba|15
350|Pellys|19
350|Peter|5
60|Peter (60)|89
350|Pizzas|46
1100|Planchao Volao|4
350|Pomos de Agua Mineral|13
100|Raspadura|0
120|Raspadura|48
700|Refresco de Lata|50
280|Refresco Frio Cups|48
2000|Ron Royal Blue|12
450|Saltitacos|11
180|Turrón de Coco (180)|24
160|Turrones de Coco (160)|41
150|Yogurt en Vaso|56
400|Pastica de Maní Molida Grande|46
140|Turrones de Maní Granos|1''';

// Identificadores de los productos que se mueven.
// Clave: "nombre|precio de cierre". Criollo empezó a $1 000.
const _ids = {
  'Refresco de Lata|700': ('lata', null, 'Refrescos de Lata', null),
  'Galletas María Medianas|550': ('maria_med', null, null, null),
  'Mentiplus Freegels|260': ('freegels', null, null, null),
  'Saltitacos|450': ('saltitacos', null, null, null),
  'Chupa Chupa XXL|100': ('chupa_xxl', null, null, null),
  'Chupa de 50|50': ('chupa_50', null, 'Chupas de 50', null),
  'Chicle con Calcomanía|50': ('chicle_calc', null, 'Chicles con Calcomanía', null),
  'Caramelo de 50|50': ('caramelo_50', null, 'Caramelos de 50', null),
  'Galletas María Mini|150': ('maria_mini', null, null, null),
  'Pizzas|350': ('pizzas', 'Pizza', null, null),
  'Cigarro Criollo de Caja|800': ('criollo', 'Caja de Cigarro Criollo', 'Cajas de Cigarro Criollo', '1000'),
  'Yogurt en Vaso|150': ('yogurt', null, null, null),
  'Refresco Frio Cups|280': ('frio_cups', null, 'Refrescos Frío Cups', null),
  // Confirmado por el director: las 50 Raspaduras del 10/12 son la de $120.
  'Raspadura|120': ('raspadura_120', null, 'Raspaduras', null),
  'Galletas Creme|300': ('creme', 'Galleta Creme', null, null),
  'Turrón de Coco (180)|180': ('turron_180', null, null, null),
};

final products = <Product>[];
final finals = <String, Dec>{};

void _loadCatalog() {
  var n = 0;
  for (final line in _a7.split('\n')) {
    final [price, name, qty] = line.split('|');
    final meta = _ids['$name|$price'];
    final id = meta?.$1 ?? 'p${n++}';
    products.add(Product(id, name, d(meta?.$4 ?? price)));
    finals[id] = d(qty);
  }
}

const day1 = CommercialDate(2026, 12, 8), day2 = CommercialDate(2026, 12, 9), day3 = CommercialDate(2026, 12, 10);
const m = ShiftKind.matutino, n = ShiftKind.nocturno;

ReportedFigure tv(String v, [FigureScope s = FigureScope.shift]) => ReportedFigure('dineroVenta', s, d(v));
ReportedFigure recogidoDia(String v) => ReportedFigure('dineroRecogido', FigureScope.day, d(v));

Cycle buildCycle({bool withFinals = true}) => Cycle([day1, day2, day3], [
      Shift(day1, m,
          cash: d('35 540'),
          entries: [
            StockIn('e1', 'lata', d('48'), order: 1),
            StockIn('e2', 'maria_med', d('10'), order: 2),
            StockIn('e3', 'freegels', d('60'), order: 3),
            StockIn('e4', 'saltitacos', d('14'), order: 4),
            StockIn('e5', 'chupa_xxl', d('103'), order: 5),
            StockIn('e6', 'chupa_50', d('70'), order: 6),
            StockIn('e7', 'chicle_calc', d('97'), order: 7),
            StockIn('e8', 'caramelo_50', d('74'), order: 8),
            StockIn('e9', 'maria_mini', d('22'), order: 9),
            StockIn('e11', 'pizzas', d('135'), order: 11),
          ],
          losses: [StockOut('pizzas', d('3')), StockOut('chicle_calc', d('2'))],
          expenses: [Expense('Frank', d('2 700'))],
          // Sin entrada que la cubra: la reinversión es la entrada física.
          reinvestments: [Reinvestment('criollo', d('1'), d('600'), order: 10)],
          unclassified: [RawField('Dato adicional no clasificado', '1 942')],
          reported: [tv('38 840')]),
      Shift(day1, n,
          cash: d('230'),
          entries: [StockIn('y1', 'yogurt', d('105'))],
          losses: [StockOut('pizzas', d('3'))],
          expenses: [Expense('Salario de María', d('7 270'))],
          reinvestments: [Reinvestment('yogurt', d('105'), d('9 750'), coveredByEntryId: 'y1')],
          reported: [tv('17 250'), recogidoDia('35 770'), tv('56 090', FigureScope.day)]),
      Shift(day2, m,
          cash: d('20 850'),
          priceChanges: [PriceChange('criollo', d('1 000'), d('800'), order: 1, countSnapshot: d('0,80'), snapshotMeaning: SnapshotMeaning.confirmed)],
          entries: [StockIn('p2', 'pizzas', d('108'), order: 2), StockIn('c26', 'criollo', d('26'), order: 3)],
          losses: [StockOut('criollo', d('0,5')), StockOut('yogurt', d('2')), StockOut('pizzas', d('3'))],
          expenses: [Expense('Frank', d('2 160'))],
          // Solapamiento: las 10 cajas están dentro de las 26 (no 36).
          reinvestments: [Reinvestment('criollo', d('10'), d('5 000'), coveredByEntryId: 'c26')],
          unclassified: [RawField('S', '1 400,5', concept: 'Salario')],
          reported: [tv('28 010')]),
      Shift(day2, n,
          cash: d('22 930'),
          entries: [StockIn('y2', 'yogurt', d('42'), order: 1), StockIn('fc', 'frio_cups', d('26'), order: 2)],
          losses: [StockOut('pizzas', d('3'))],
          reinvestments: [Reinvestment('yogurt', d('42'), d('3 900'), coveredByEntryId: 'y2')],
          reported: [tv('26 830'), recogidoDia('43 780'), tv('54 840', FigureScope.day)]),
      Shift(day3, m,
          cash: d('45 230'),
          entries: [StockIn('p3', 'pizzas', d('109'), order: 1), StockIn('r50', 'raspadura_120', d('50'), order: 2)],
          losses: [StockOut('pizzas', d('2')), StockOut('creme', d('1'))],
          expenses: [Expense('Frank', d('2 180'))],
          reinvestments: [Reinvestment('raspadura_120', d('50'), d('4 250'), coveredByEntryId: 'r50')],
          reported: [tv('51 660')]),
      Shift(day3, n,
          cash: d('17 460'),
          entries: [StockIn('y3', 'yogurt', d('56'))],
          losses: [StockOut('pizzas', d('5')), StockOut('turron_180', d('1'))],
          reinvestments: [Reinvestment('yogurt', d('56'), d('5 200'), coveredByEntryId: 'y3')],
          reported: [tv('22 660'), recogidoDia('62 690'), tv('74 320', FigureScope.day)]),
    ], finalCount: withFinals ? finals : const {});

// A.6 con las decisiones del director: el nombre no cambia con la cantidad
// y 0,80 = conteo físico total del Criollo al cambiar el precio.
const expectedClose = '''CIERRE DE CICLO — 08-10/12/2026
DINERO RECOGIDO
- Día 1: \$35 770
- Día 2: \$43 780
- Día 3: \$62 690
TOTAL: \$142 240
DINERO DE VENTA TOTAL
- Día 1: \$56 090
- Día 2: \$54 840
- Día 3: \$74 320
TOTAL: \$185 250
DINERO MATUTINO
Día 1 — 08/12/2026: Efectivo \$35 540; Total \$38 840
Día 2 — 09/12/2026: Efectivo \$20 850; Total \$28 010
Día 3 — 10/12/2026: Efectivo \$45 230; Total \$51 660
TOTAL EFECTIVO: \$101 620
TOTAL: \$118 510
DINERO NOCTURNO
Día 1 — 08/12/2026: Efectivo \$230; Total \$17 250
Día 2 — 09/12/2026: Efectivo \$22 930; Total \$26 830
Día 3 — 10/12/2026: Efectivo \$17 460; Total \$22 660
TOTAL EFECTIVO: \$40 620
TOTAL: \$66 740
GASTOS
- Frank: \$7 040
- Salario de María: \$7 270
TOTAL: \$14 310
REINVERSIONES
- 1 Cigarro Criollo de Caja: \$600
- 105 Yogurt en Vaso: \$9 750
- 10 Cigarro Criollo de Caja: \$5 000
- 42 Yogurt en Vaso: \$3 900
- 50 Raspadura: \$4 250
- 56 Yogurt en Vaso: \$5 200
TOTAL: \$28 700
CAMBIOS DE PRECIOS
Día 2 — 09/12/2026 (Matutino)
- Cigarro Criollo de Caja: de \$1 000 a \$800.
ENTRADAS
Día 1 — 08/12/2026
- 48 Refresco de Lata
- 10 Galletas María Medianas
- 60 Mentiplus Freegels
- 14 Saltitacos
- 103 Chupa Chupa XXL
- 70 Chupa de 50
- 97 Chicle con Calcomanía
- 74 Caramelo de 50
- 22 Galletas María Mini
- 1 Cigarro Criollo de Caja
- 135 Pizzas
- 105 Yogurt en Vaso
Día 2 — 09/12/2026
- 108 Pizzas
- 26 Cigarro Criollo de Caja
- 42 Yogurt en Vaso
- 26 Refresco Frio Cups
Día 3 — 10/12/2026
- 109 Pizzas
- 50 Raspadura
- 56 Yogurt en Vaso
BAJAS
- 19 Pizzas
- 2 Chicle con Calcomanía
- 0,5 Cigarro Criollo de Caja
- 2 Yogurt en Vaso
- 1 Galletas Creme
- 1 Turrón de Coco (180)
FINALES''';

void main() {
  _loadCatalog();
  final cycle = buildCycle();
  final catalog = {for (final p in products) p.id: p};
  final reports = Reports(products);

  test('A.1: Dinero de Venta de los seis turnos = efectivo + gastos + reinversiones', () {
    final got = [for (final s in cycle.shifts) Engine.shift(s).dineroVenta!.money()];
    expect(got, [r'$38 840', r'$17 250', r'$28 010', r'$26 830', r'$51 660', r'$22 660']);
  });

  test('A.2: acumulados diarios', () {
    final days = Engine.days(cycle);
    expect([for (final x in days) x.cash!.money()], [r'$35 770', r'$43 780', r'$62 690']);
    expect([for (final x in days) x.dineroVenta!.money()], [r'$56 090', r'$54 840', r'$74 320']);
  });

  test('A.6: cierre de ciclo literal y finales de A.7', () {
    final text = reports.cycleClose(cycle);
    final [head, tail] = text.split('\nFINALES\n');
    expect('$head\nFINALES', expectedClose);
    final lines = tail.split('\n');
    expect(lines, hasLength(51));
    expect(lines, contains('800 - Cigarro Criollo de Caja - 23,55'));
    expect(lines, contains('1100 - Cigarro H.U. Sin Filtro - 18,30'));
    expect(lines, contains('120 - Raspadura - 48'));
    expect(lines, contains('100 - Raspadura - 0'));
  });

  test('A.3: cambio global de precio; la entrada simultánea usa el nuevo', () {
    final criollo = catalog['criollo']!;
    expect(Engine.priceAt(criollo, cycle.shifts, Instant(day2, m, 0)), d('1000'));
    expect(Engine.priceAt(criollo, cycle.shifts, Instant(day2, m, 1)), d('800'));
    expect(Engine.closingPrice(criollo, cycle), d('800'));
    expect(Reconciler.prices(cycle, catalog), isEmpty);
  });

  test('Conciliación: cifras declaradas cuadran; pendientes conservados', () {
    final issues = Reconciler.financial(cycle);
    // Solo 1 942 sigue pendiente; S = Salario es nota y 0,80 es conteo confirmado.
    expect(issues.single.problem, 'Dato sin clasificar');
    expect(issues.single.evidence, contains('1 942'));
    final manana2 = reports.shiftReport(cycle, cycle.shifts[2]);
    expect(manana2, contains('NOTAS\n- Salario: 1 400,5'));
    expect(Engine.shift(cycle.shifts[2]).dineroVenta, d('28 010')); // el salario no se suma
  });

  test('Cifra declarada errónea genera incidencia con diferencia', () {
    final bad = Cycle([day1], [Shift(day1, m, cash: d('100'), reported: [tv('150')])]);
    final i = Reconciler.financial(bad).single;
    expect(i.evidence, contains(r'diferencia $50'));
  });

  test('10.2: informe nocturno con acumulados y aviso si falta el matutino', () {
    final night = reports.shiftReport(cycle, cycle.shifts[1]);
    expect(night, contains(r'Efectivo del turno: $230'));
    expect(night, contains(r'Dinero de Venta del turno: $17 250'));
    expect(night, contains(r'Dinero recogido del día: $35 770'));
    expect(night, contains(r'Dinero de Venta agregado de los dos turnos: $56 090'));
    final partial = Cycle([day1], [cycle.shifts[1]]);
    expect(reports.shiftReport(partial, cycle.shifts[1]),
        contains('Acumulado diario incompleto: falta el turno Matutino'));
  });

  test('6.5: saldo teórico sin doble conteo de reinversiones; diferencia no explicada', () {
    final th = Engine.theoreticalBalance('criollo', d('10'), cycle.shifts)!;
    expect(th, d('36,5')); // 10 + 1 + 26 − 0,5 (las 10 cajas reinvertidas ya están en las 26)
    expect(Engine.unexplainedDifference(finals['criollo'], th), d('-12,95'));
    expect(Engine.theoreticalBalance('criollo', null, cycle.shifts), isNull);
  });

  test('Sin conteo final: la línea lo dice, no usa saldo teórico', () {
    final lines = reports.finalInventoryLines(buildCycle(withFinals: false));
    expect(lines.first, '50 - Caramelo de 50 - sin conteo físico');
  });
}
