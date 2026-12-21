import 'package:control_core/control_core.dart';
import 'package:test/test.dart';

Dec d(String s) => Dec.parse(s);
const d1 = CommercialDate(2026, 12, 8), d2 = CommercialDate(2026, 12, 9), d3 = CommercialDate(2026, 12, 10);
final pizza = Product('1', 'Pizzas', d('100'));
final criollo = Product('2', 'Cigarro Criollo de Caja', d('1000'), step: d('0,05'));
final yogurt = Product('3', 'Yogurt en Vaso', d('120'));
final catalog = {for (final p in [pizza, criollo, yogurt]) p.id: p};

void main() {
  test('caja esperada del turno: ventas anotadas − gastos − reinversiones', () {
    final s = Shift(d1, ShiftKind.matutino,
        cash: d('1500'),
        sales: [Sale('1', d('10'), order: 1), Sale('2', d('0,15'), order: 2)],
        expenses: [Expense('Frank', d('300'))]);
    final c = ShiftCash.of(s, catalog, [s]);
    expect(c.noted, d('1150')); // 10 × 100 + 0,15 × 1000
    expect(c.expected, d('850'));
    expect(c.difference, d('650')); // sobra
  });

  test('sin ventas anotadas no hay diferencia de caja', () {
    final s = Shift(d1, ShiftKind.matutino, cash: d('500'));
    expect(ShiftCash.of(s, catalog, [s]).difference, isNull);
  });

  test('500 pizzas que entran y no quedan cuentan como salidas y dinero esperado', () {
    final shifts = [
      Shift(d1, ShiftKind.matutino, cash: d('50000'), entries: [StockIn('e', '1', d('500'), order: 1)]),
    ];
    final c = Cycle([d1, d2, d3], shifts, openingCount: {}, finalCount: {'1': d('0')});
    final b = CycleBalance.of(c, [pizza]);
    final l = b.lines.single;
    expect(l.sold, d('500'));
    expect(l.unnoted, d('500'));
    expect(b.expected, d('50000'));
    expect(b.difference, Dec.zero);
    expect(b.shiftsWithoutCash, 0);
  });

  test('cambio de precio con conteo reparte lo salido entre los dos precios', () {
    final shifts = [
      Shift(d2, ShiftKind.matutino, priceChanges: [
        PriceChange('2', d('1000'), d('800'), order: 5, countSnapshot: d('0,80'), snapshotMeaning: SnapshotMeaning.confirmed)
      ], entries: [
        StockIn('e', '2', d('26'), order: 6)
      ]),
    ];
    final c = Cycle([d1, d2, d3], shifts, openingCount: {'2': d('2')}, finalCount: {'2': d('23,55')});
    final l = CycleBalance.of(c, [criollo]).lines.single;
    // Antes: 2 − 0,80 = 1,20 a $1 000. Después: 0,80 + 26 − 23,55 = 3,25 a $800.
    expect(l.sold, d('4,45'));
    expect(l.money, d('1200') + d('2600'));
    expect(l.estimated, isFalse);
  });

  test('cambio de precio sin conteo: estimado al precio nuevo', () {
    final shifts = [
      Shift(d2, ShiftKind.matutino, priceChanges: [PriceChange('1', d('100'), d('120'), order: 1)]),
    ];
    final c = Cycle([d1, d2, d3], shifts, openingCount: {'1': d('10')}, finalCount: {'1': d('4')});
    final l = CycleBalance.of(c, [pizza]).lines.single;
    expect(l.money, d('720'));
    expect(l.estimated, isTrue);
  });

  test('sugerencias exactas: un mismo producto en fracciones y combinaciones', () {
    final cat = [
      (product: pizza, price: d('100')),
      (product: criollo, price: d('800')),
      (product: yogurt, price: d('120')),
    ];
    final s = suggestForgotten(d('120'), cat, weight: {'3': 5});
    // 120 = 1 yogurt = 0,15 Criollo (3 cigarros × $40).
    final singles = [for (final x in s.where((x) => x.pieces == 1)) (x.items.single.product.name, x.items.single.qty)];
    expect(singles, containsAll([('Yogurt en Vaso', d('1')), ('Cigarro Criollo de Caja', d('0,15'))]));
    expect(s.first.items.single.product, yogurt); // más vendido primero a igual tamaño
    final mixed = suggestForgotten(d('340'), cat);
    expect(mixed.any((x) => x.pieces == 2), isTrue); // p. ej. 1 pizza + 2 yogurt
    for (final x in mixed) {
      final total = x.items.fold(Dec.zero, (a, i) => a + i.qty * cat.firstWhere((c) => c.product == i.product).price);
      expect(total, d('340'));
    }
  });

  test('diferencia negativa o cero: sin sugerencias', () {
    expect(suggestForgotten(d('-50'), [(product: pizza, price: d('100'))]), isEmpty);
  });
}
