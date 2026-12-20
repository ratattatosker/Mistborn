import 'package:control_core/control_core.dart';
import 'package:test/test.dart';

Dec d(String s) => Dec.parse(s);
const d1 = CommercialDate(2026, 12, 8), d2 = CommercialDate(2026, 12, 9), d3 = CommercialDate(2026, 12, 10);
const m = ShiftKind.matutino, n = ShiftKind.nocturno;

void main() {
  final p = Product('x', 'Pizzas', d('350'));

  test('cambios en día 1 (tras movimientos del mismo turno), día 2 y día 3', () {
    final shifts = [
      Shift(d1, m,
          cash: d('0'),
          entries: [StockIn('a', 'x', d('10'), order: 1), StockIn('b', 'x', d('5'), order: 3)],
          priceChanges: [PriceChange('x', d('350'), d('360'), order: 2)]),
      Shift(d2, n, cash: d('0'), priceChanges: [PriceChange('x', d('360'), d('380'), order: 1)]),
      Shift(d3, m,
          cash: d('0'),
          priceChanges: [PriceChange('x', d('380'), d('390'), order: 1), PriceChange('x', d('390'), d('400'), order: 2)]),
    ];
    final c = Cycle([d1, d2, d3], shifts);
    // La entrada anterior al cambio del día 1 entró a 350; la posterior, a 360.
    expect(Engine.priceAt(p, shifts, Instant(d1, m, 1)), d('350'));
    expect(Engine.priceAt(p, shifts, Instant(d1, m, 3)), d('360'));
    expect(Engine.priceAt(p, shifts, Instant(d2, m, 99)), d('360')); // el nocturno aún no ha llegado
    expect(Engine.priceAt(p, shifts, Instant(d2, n, 1)), d('380'));
    // Dos cambios en el mismo turno: manda el orden, no el día.
    expect(Engine.priceAt(p, shifts, Instant(d3, m, 1)), d('390'));
    expect(Engine.closingPrice(p, c), d('400'));
    expect(Reconciler.prices(c, {'x': p}), isEmpty);
    // Precio anterior que no cuadra con la línea temporal: incidencia.
    final bad = Cycle([d1], [Shift(d1, m, priceChanges: [PriceChange('x', d('999'), d('400'))])]);
    expect(Reconciler.prices(bad, {'x': p}).single.problem, 'Precio anterior no coincide con el vigente');
  });
}
