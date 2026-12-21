import 'package:control_core/control_core.dart';
import 'package:test/test.dart';

Dec d(String s) => Dec.parse(s);

final catalog = [
  CatalogEntry('pizzas', 'Pizzas', d('350')),
  CatalogEntry('criollo', 'Cigarro Criollo de Caja', d('1000')),
  CatalogEntry('yogurt', 'Yogurt en Vaso', d('150')),
  CatalogEntry('turron180', 'Turrón de Coco (180)', d('180')),
  CatalogEntry('turron160', 'Turrones de Coco (160)', d('160')),
  CatalogEntry('r100', 'Raspadura', d('100')),
  CatalogEntry('r120', 'Raspadura', d('120')),
];

// 09/12 matutino del Anexo A, escrito como mensaje de WhatsApp recibido el 10/12.
const msg = '''[10/12/26, 07:40] Ana: Informe matutino 09/12
Entradas: 108 Pizzas; 26 Cajas de Cigarro Criollo (precio \$800)
Bajas: 0,5 Cigarro Criollo de Caja; 2 Yogurt; 3 Pizzas
Gasto: Frank \$2 160
Reinversión: 10 Cajas de Criollo por \$5 000
Cambio de precio: Cigarro Criollo de Caja de 1000 a 800 (0,80)
Efectivo \$20 850
TV \$28 010
S: 1 400,5''';

List<DraftKind> kinds(MessageDraft m) => [for (final x in m.items) x.kind];

void main() {
  test('estructura: remitente, recepción, fecha comercial, turno y secciones', () {
    final m = interpretMessage(msg, catalog: catalog, defaultYear: 2026);
    expect(m.sender, 'Ana');
    expect(m.received, DateTime(2026, 12, 10, 7, 40));
    expect(m.date, const CommercialDate(2026, 12, 9)); // la fecha del texto, no la de envío
    expect(m.kind, ShiftKind.matutino);
    expect(kinds(m), [
      DraftKind.entrada, DraftKind.entrada, //
      DraftKind.baja, DraftKind.baja, DraftKind.baja,
      DraftKind.gasto, DraftKind.reinversion, DraftKind.precio,
      DraftKind.efectivo, DraftKind.nota, DraftKind.nota,
    ]);
    final i = m.items;
    expect(i[0].productId, 'pizzas');
    expect(i[1].doubt, Doubt.product); // «Cajas de Cigarro Criollo» no es exacto: pregunta
    expect(i[1].candidates.first.id, 'criollo');
    expect(i[1].hintPrice, d('800'));
    expect(i[2].qty, d('0,5'));
    expect(i[2].productId, 'criollo');
    expect(i[3].doubt, Doubt.product); // «Yogurt»
    expect(i[5].label, 'Frank');
    expect(i[5].amount, d('2160'));
    expect(i[6].amount, d('5000'));
    expect(i[7].oldPrice, d('1000'));
    expect(i[7].newPrice, d('800'));
    expect(i[7].count, d('0,80'));
    expect(i[8].amount, d('20850'));
    expect(i[9].doubt, Doubt.label); // TV: desconocida, no se supone
    expect(i[9].label, 'TV');
    expect(i[10].label, 'S');
    expect(i[10].text, '1 400,5'); // se conserva íntegro
    expect(m.blocking.length, 3); // dos productos y la reinversión sin producto aún
  });

  test('respuestas del usuario: productos agrupados, cobertura y conceptos', () {
    final m = interpretMessage(msg, catalog: catalog, defaultYear: 2026);
    expect(assignProduct(m, 'Cajas de Cigarro Criollo', 'criollo'), 1);
    assignProduct(m, 'Yogurt', 'yogurt');
    assignProduct(m, 'Cajas de Criollo', 'criollo');
    final r = m.items[6];
    expect(r.doubt, Doubt.coverage); // hay entrada de Criollo: ¿la misma mercancía?
    r
      ..coveredBy = m.items[1]
      ..coverageDecided = true
      ..doubt = Doubt.none;
    applyConcept(m.items[9], 'dv_turno');
    applyConcept(m.items[10], 'nota:Salario');
    expect(m.blocking, isEmpty);

    final shift = previewShift(const Shift(CommercialDate(2026, 12, 9), ShiftKind.matutino), m);
    final t = Engine.shift(shift);
    expect(t.dineroVenta, d('28010'));
    expect(shift.unclassified.single.concept, 'Salario');
    expect(Engine.physicalIns(shift).map((x) => x.qty), [d('108'), d('26')]); // las 10 no suman
    final c = Cycle([shift.date], [shift]);
    expect(Reconciler.financial(c), isEmpty); // TV declarado cuadra con el cálculo
    final criollo = Product('criollo', 'Cigarro Criollo de Caja', d('1000'));
    // El cambio del mensaje va antes que sus entradas.
    final entry = shift.entries.firstWhere((e) => e.productId == 'criollo');
    expect(Engine.priceAt(criollo, c.shifts, Instant(shift.date, shift.kind, entry.order)), d('800'));
  });

  test('alias y conceptos aprendidos se aplican sin preguntar', () {
    final m = interpretMessage(msg,
        catalog: catalog,
        defaultYear: 2026,
        lexicon: const Lexicon(
            products: {'cajas de cigarro criollo': 'criollo', 'cajas de criollo': 'criollo', 'yogurt': 'yogurt'},
            concepts: {'tv': 'dv_turno', 's': 'nota:Salario'}));
    expect(m.items[1].productId, 'criollo');
    expect(m.items[1].why, contains('Alias aprendido'));
    expect(m.items[9].kind, DraftKind.reportado);
    expect(m.items[10].concept, 'Salario');
    expect(m.blocking.single.doubt, Doubt.coverage); // la cobertura siempre se decide
  });

  test('nocturno con acumulados: el diario se concilia, no se suma', () {
    const night = '''08/12 Nocturno
Entradas: 105 Yogurt en Vaso.
Bajas: 3 Pizzas.
Gasto: Salario de María \$7 270. Reinversión: 105 Yogurt en Vaso por \$9 750.
Efectivo \$230
Dinero de Venta del turno \$17 250
Dinero recogido diario \$35 770
Dinero de Venta del día \$56 090
Dinero de venta \$1''';
    final m = interpretMessage(night, catalog: catalog, defaultYear: 2026);
    expect(m.date, const CommercialDate(2026, 12, 8));
    expect(m.kind, ShiftKind.nocturno);
    final rep = m.items.where((x) => x.kind == DraftKind.reportado).toList();
    expect([for (final x in rep) (x.reportedConcept, x.scope)], [
      ('dineroVenta', FigureScope.shift),
      ('dineroRecogido', FigureScope.day),
      ('dineroVenta', FigureScope.day),
      (null, null),
    ]);
    expect(rep.last.doubt, Doubt.scope); // «Dinero de venta» sin alcance: pregunta
    final g = m.items.firstWhere((x) => x.kind == DraftKind.gasto);
    expect(g.label, 'Salario de María');
    expect(m.items.firstWhere((x) => x.kind == DraftKind.reinversion).doubt, Doubt.coverage);
  });

  test('nombre con paréntesis y productos homónimos', () {
    final m = interpretMessage('Bajas: 1 Turrón de Coco (180); 2 Raspadura; 4 Raspadura (120)',
        catalog: catalog, defaultYear: 2026);
    expect(m.items[0].productId, 'turron180');
    expect(m.items[1].doubt, Doubt.product); // dos «Raspadura»: elegir
    expect(m.items[1].candidates.map((c) => c.id).toSet(), {'r100', 'r120'});
    expect(m.items[2].doubt, Doubt.product); // aunque el precio orienta, se confirma
    expect(m.items[2].candidates.first.id, 'r120');
  });

  test('duplicados y conflicto con lo ya registrado', () {
    final m = interpretMessage('Entradas: 108 Pizzas\nEfectivo 500\nGasto: Frank 10', catalog: catalog, defaultYear: 2026);
    checkAgainstShift(
        m,
        Shift(const CommercialDate(2026, 12, 9), ShiftKind.matutino,
            cash: d('400'), entries: [StockIn('1', 'pizzas', d('108'))], expenses: [Expense('frank', d('10'))]));
    expect(m.items[0].doubt, Doubt.duplicate);
    expect(m.items[0].include, isFalse);
    expect(m.items[1].doubt, Doubt.conflict);
    expect(m.items[2].doubt, Doubt.duplicate);
  });

  test('líneas sin interpretar se conservan', () {
    final m = interpretMessage('Hoy llovió mucho\nEfectivo 100', catalog: catalog, defaultYear: 2026);
    expect(m.items.first.kind, DraftKind.nota);
    expect(m.items.first.label, 'Hoy llovió mucho');
    expect(m.items.first.blocking, isFalse);
  });

  test('candidatos con prefijos y erratas', () {
    final cat = [
      CatalogEntry('y', 'Yogurt en Vaso', d('150')),
      CatalogEntry('m', 'Galletas María Medianas', d('550')),
      CatalogEntry('f', 'Mentiplus Freegels', d('260')),
      CatalogEntry('p', 'Pizzas', d('350')),
    ];
    final m = interpretMessage('Entradas: 1 Yogur; 10 María Mediana (550); 60 Freegells', catalog: cat, defaultYear: 2026);
    expect([for (final x in m.items) x.candidates.first.id], ['y', 'm', 'f']);
    expect(m.items.every((x) => x.doubt == Doubt.product), isTrue); // propone, no decide
  });

  test('AC-13: corregir un dato cambia vista previa, saldo teórico e informe antes de confirmar', () {
    final m = interpretMessage('08/12 matutino\nEfectivo 1 000\nGastos: Frank 200\nBajas: 2 Pizzas',
        catalog: catalog, defaultYear: 2026);
    final empty = Shift(const CommercialDate(2026, 12, 8), ShiftKind.matutino);
    Shift pv() => previewShift(empty, m);
    expect(Engine.shift(pv()).dineroVenta, d('1200'));
    expect(Engine.theoreticalBalance('pizzas', d('10'), [pv()]), d('8'));
    final gasto = m.items.firstWhere((x) => x.amount == d('200'));
    final baja = m.items.firstWhere((x) => x.qty == d('2'));
    gasto.amount = d('300');
    baja.qty = d('3');
    expect(Engine.shift(pv()).dineroVenta, d('1300'));
    expect(Engine.theoreticalBalance('pizzas', d('10'), [pv()]), d('7'));
    final r = Reports([Product('pizzas', 'Pizzas', d('350'))]).shiftReport(Cycle([empty.date], [pv()]), pv());
    expect(r, contains('Dinero de Venta: 1300'));
  });

  test('huella de formato: estable entre días, distinta con otras etiquetas, ajena a lo aprendido', () {
    const a = '08/12 matutino\nEntradas: 5 Pizzas\nEfectivo 1 000\nTV 2 000';
    const b = '[10/12/26, 20:00] Ana: 09/12 nocturno\nTV 3 500\nBajas: 2 Yogur\nEfectivo: 900';
    const c = '08/12 matutino\nEfectivo 1 000\nRecogido 2 000';
    expect(formatKey(a), 'efectivo · tv');
    expect(formatKey(b), formatKey(a));
    expect(formatKey(c), isNot(formatKey(a)));
    expect(formatKey('08/12 matutino\nEfectivo 1 000'), isNull);
    // El motivo dice de dónde sale la regla.
    final m = interpretMessage(a,
        catalog: catalog,
        lexicon: const Lexicon(concepts: {'tv': 'dv_turno'}, origin: {'concepto:tv': 'de Ana'}),
        defaultYear: 2026);
    expect(m.items.firstWhere((x) => x.label == 'TV').why, 'Equivalencia aprendida (de Ana): «TV»');
  });

  test('D-13: informe del turno con la fórmula del director y vuelta por el intérprete', () {
    const expected = '''Entradas 21/12/26 Matutino Isabel
99 pizzas
42 pastel de Guayaba (200)

Gastos
1980 Prehorneo (Andrés)

Bajas
3 pizzas
1 yogurt

Reinversión
5460 en 42 pastel de Guayaba (200)

Efectivo: 43 930
Dinero de Venta: 51 370''';
    final s = Shift(const CommercialDate(2026, 12, 21), ShiftKind.matutino,
        worker: 'Isabel',
        cash: d('43930'),
        entries: [StockIn('e1', 'pizzas', d('99'), order: 1)],
        losses: [StockOut('pizzas', d('3'), order: 2), StockOut('yogurt', d('1'), order: 3)],
        expenses: [Expense('Prehorneo (Andrés)', d('1980'))],
        reinvestments: [Reinvestment('pastel', d('42'), d('5460'), order: 4)]);
    final r = Reports([
      Product('pizzas', 'pizzas', d('350')),
      Product('yogurt', 'yogurt', d('150')),
      Product('pastel', 'pastel de Guayaba (200)', d('200')),
    ]).shiftReport(Cycle([s.date], [s]), s);
    expect(r, expected);

    final m = interpretMessage(expected,
        catalog: [...catalog, CatalogEntry('pastel', 'Pastel de Guayaba (200)', d('200'))], defaultYear: 2026);
    expect(m.date, const CommercialDate(2026, 12, 21));
    expect(m.kind, ShiftKind.matutino);
    expect(kinds(m), [
      DraftKind.trabajador, DraftKind.entrada, DraftKind.entrada, DraftKind.gasto, //
      DraftKind.baja, DraftKind.baja, DraftKind.reinversion, DraftKind.efectivo, DraftKind.reportado,
    ]);
    expect(m.items.first.text, 'Isabel');
    final g = m.items.firstWhere((x) => x.kind == DraftKind.gasto);
    expect((g.label, g.amount), ('Prehorneo (Andrés)', d('1980')));
    final ri = m.items.firstWhere((x) => x.kind == DraftKind.reinversion);
    expect((ri.amount, ri.qty, ri.productId), (d('5460'), d('42'), 'pastel'));
  });

  test('reinversión «5500 en 50 pasticas»: dinero primero', () {
    final m = interpretMessage('20/12 nocturno\nReinversión\n5500 en 50 Pizzas', catalog: catalog, defaultYear: 2026);
    final ri = m.items.single;
    expect((ri.kind, ri.amount, ri.qty, ri.productId), (DraftKind.reinversion, d('5500'), d('50'), 'pizzas'));
  });
}
