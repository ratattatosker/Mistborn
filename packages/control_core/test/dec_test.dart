import 'package:control_core/control_core.dart';
import 'package:test/test.dart';

Dec d(String s) => Dec.parse(s);

void main() {
  test('parseo regional', () {
    expect(d('23,55').toCanonical(), '23.55');
    expect(d('0,80').format(), '0,80');
    expect(d('35 770'), Dec.int(35770));
    expect(d(r'$1 000'), Dec.int(1000));
    expect(d('1.400,5').toCanonical(), '1400.5');
    expect(d('1.000'), Dec.int(1000));
    expect(d('0.5').format(), '0,5');
    expect(() => d('abc'), throwsFormatException);
    // Como se teclea al contar: sin el cero delante, con coma final, y 0.150 no es 150.
    expect(d(',15'), d('0,15'));
    expect(d('.15'), d('0,15'));
    expect(d('12,'), Dec.int(12));
    expect(d('0.150'), d('0,15'));
    expect(() => d(','), throwsFormatException);
  });

  test('aritmética exacta', () {
    expect((d('0,5') * d('12,50')).toCanonical(), '6.250');
    expect(d('23,55') + d('18,30'), d('41,85'));
    expect(d('0,1') + d('0,2'), d('0,3'));
    expect(d('4 250').div(d('50'), 2), d('85'));
    expect(d('1').div(d('3'), 4).toCanonical(), '0.3333');
    expect(d('2').div(d('3'), 2).toCanonical(), '0.67');
    expect(d('-2').div(d('3'), 2).toCanonical(), '-0.67');
  });

  test('importes grandes y formato', () {
    final big = d('999 999 999 999,99') + d('0,01');
    expect(big.money(), r'$1 000 000 000 000');
    expect(d('-2180.00').money(), r'-$2 180');
    expect(d('12,50').money(), r'$12,50');
    expect(d('-1234,5').format(group: true), '-1 234,5');
  });
}
