import 'dart:convert';

import 'package:control_core/control_core.dart';
import 'package:test/test.dart';

Dec d(String s) => Dec.parse(s);
const day = CommercialDate(2026, 12, 8);

void main() {
  final products = [Product('1', 'Cigarro Criollo de Caja', d('1000')), Product('2', 'Peter (60)', d('60'))];
  final cycle = Cycle([day], [
    Shift(day, ShiftKind.matutino,
        cash: d('100'),
        expenses: [Expense('Frank', d('10')), Expense('frank ', d('5'))],
        losses: [StockOut('1', d('0,5'), order: 1)],
        priceChanges: [PriceChange('1', d('1000'), d('800'), order: 2, countSnapshot: d('0,80'))],
        entries: [StockIn('9', '1', d('26'), order: 3)],
        reinvestments: [Reinvestment('1', d('10'), d('5000'), coveredByEntryId: '9', order: 4)]),
  ], openingCount: {'1': d('1,30')}, finalCount: {'1': d('23,55')});

  test('JSON conserva decimales canónicos e identidad', () {
    final j = jsonDecode(cycleToJson(cycle, products, status: 'abierto')) as Map<String, dynamic>;
    expect(j['version'], exportFormatVersion);
    expect(j['finalCount'], {'1': '23.55'});
    final s = (j['shifts'] as List).single as Map<String, dynamic>;
    expect(s['dineroVenta'], '5115');
    expect((s['priceChanges'] as List).single['countAtChange'], '0.80');
    expect((s['reinvestments'] as List).single['coveredByEntry'], '9');
  });

  test('CSV del inventario final', () {
    expect(finalInventoryCsv(cycle, products), 'precio;producto;cantidad\n800;Cigarro Criollo de Caja;23,55\n60;Peter (60);');
  });

  test('texto precio - producto - cantidad', () {
    final ls = parseCountText('FINALES\n800 - Cigarro Criollo de Caja - 23,55\n\n1 100 - Cigarro H.U. Sin Filtro - 18,30\n60 - Peter (60) - 89\n120 - Raspadura - 48\nbasura');
    expect(ls.map((l) => l.ok), [false, true, true, true, true, false]);
    expect(ls[2].price, d('1100'));
    expect(ls[2].name, 'Cigarro H.U. Sin Filtro');
    expect(ls[2].qty, d('18,30'));
    expect(ls[0].lineNo, 1);
    expect(ls[5].lineNo, 7);
    final cat = [(id: 'a', name: 'Raspadura', price: d('100')), (id: 'b', name: 'raspadura', price: d('120'))];
    expect(matchProduct(ls[4], cat), 'b');
    expect(matchProduct(ParsedCountLine(1, '', price: d('90'), name: 'Raspadura', qty: d('1')), cat), isNull);
  });

  test('catálogo: precio - producto sin cantidad', () {
    final ls = parseCountText('800 - Cigarro Criollo de Caja\n\$1 100 - Coca-Cola Lata\n120 - Raspadura - 48');
    expect(ls.map((l) => l.ok), [true, true, true]);
    expect([for (final l in ls) l.qty], [null, null, d('48')]);
    expect(ls[1].price, d('1100'));
    expect(ls[1].name, 'Coca-Cola Lata');
  });

  test('reimporta el CSV propio (sin conteo = línea no importable)', () {
    final ls = parseCountText('precio;producto;cantidad\n800;Cigarro Criollo de Caja;23,55\n60;"Peter ""60""";89\n60;Peter (60);');
    expect(ls, hasLength(3)); // la cabecera se omite
    expect(ls[0].qty, d('23,55'));
    expect(ls[1].name, 'Peter "60"');
    expect(ls[2].ok, isFalse);
  });

  test('estadísticas: gastos agrupados, bajas valoradas al precio del momento, diferencia', () {
    final st = CycleStats.of(cycle, products);
    expect(st.expensesByConcept, {'Frank': d('15')});
    expect(st.lossesByProduct['1']!.value, d('500')); // 0,5 × 1 000 (antes del cambio)
    expect(st.reinvestmentsByProduct['1']!.qty, d('10'));
    expect(st.unexplained, {'1': d('-3,25')}); // 23,55 − (1,30 + 26 − 0,5)
  });
}
