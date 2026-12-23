/// Decimal exacto en base 10: valor = units / 10^scale.
/// Sin coma flotante binaria; la escala se conserva ("0,80" sigue siendo 0,80).
class Dec implements Comparable<Dec> {
  final BigInt units;
  final int scale;

  const Dec._(this.units, this.scale);

  static final Dec zero = Dec._(BigInt.zero, 0);

  factory Dec.int(int v) => Dec._(BigInt.from(v), 0);

  /// Acepta "23,55", "0.5", "35 770", "$1 000", "1.400,5", "-2".
  /// Coma = separador decimal (convención del negocio). Un punto solo es
  /// decimal si no hay coma y no tiene exactamente 3 cifras detrás (miles).
  factory Dec.parse(String raw) {
    var s = raw.trim().replaceAll(RegExp(r'[\s  $]'), '');
    if (s.isEmpty) throw FormatException('Número vacío', raw);
    if (s.contains(',')) {
      s = s.replaceAll('.', '').replaceAll(',', '.');
    } else if (RegExp(r'^-?[1-9]\d{0,2}(\.\d{3})+$').hasMatch(s)) {
      s = s.replaceAll('.', '');
    }
    // «,15» es 0,15 y «12,» es 12: así se teclean los sueltos.
    final m = RegExp(r'^(-?)(\d*)(?:\.(\d*))?$').firstMatch(s);
    final frac = m?.group(3) ?? '';
    final u = m == null ? null : BigInt.tryParse('${m.group(2)}$frac');
    if (m == null || u == null) throw FormatException('Número no válido', raw);
    return Dec._(m.group(1) == '-' ? -u : u, frac.length);
  }

  static BigInt _p10(int n) => BigInt.from(10).pow(n);

  BigInt _at(int s) => units * _p10(s - scale);

  Dec operator +(Dec o) {
    final s = scale > o.scale ? scale : o.scale;
    return Dec._(_at(s) + o._at(s), s);
  }

  Dec operator -(Dec o) => this + (-o);
  Dec operator -() => Dec._(-units, scale);
  Dec operator *(Dec o) => Dec._(units * o.units, scale + o.scale);

  /// División con escala de salida explícita y redondeo half-up.
  Dec div(Dec o, int outScale) {
    if (o.units == BigInt.zero) throw ArgumentError('División por cero');
    final num = units * _p10(outScale + o.scale);
    final den = o.units * _p10(scale);
    var q = num ~/ den;
    final r = num.remainder(den).abs() * BigInt.two;
    if (r >= den.abs()) q += (num.isNegative != den.isNegative) ? -BigInt.one : BigInt.one;
    return Dec._(q, outScale);
  }

  bool get isZero => units == BigInt.zero;
  bool get isNegative => units.isNegative;
  bool get isInteger => units.remainder(_p10(scale)) == BigInt.zero;

  @override
  int compareTo(Dec o) {
    final s = scale > o.scale ? scale : o.scale;
    return _at(s).compareTo(o._at(s));
  }

  bool operator <(Dec o) => compareTo(o) < 0;
  bool operator >(Dec o) => compareTo(o) > 0;

  @override
  bool operator ==(Object o) => o is Dec && compareTo(o) == 0;

  @override
  int get hashCode => _trimmed().units.hashCode;

  Dec _trimmed() {
    var u = units, s = scale;
    while (s > 0 && u.remainder(BigInt.from(10)) == BigInt.zero) {
      u = u ~/ BigInt.from(10);
      s--;
    }
    return Dec._(u, s);
  }

  /// Forma canónica para persistir: punto decimal, escala original.
  String toCanonical() {
    final neg = units.isNegative;
    final digits = units.abs().toString().padLeft(scale + 1, '0');
    final ip = digits.substring(0, digits.length - scale);
    final fp = digits.substring(digits.length - scale);
    return '${neg ? '-' : ''}$ip${scale > 0 ? '.$fp' : ''}';
  }

  /// Formato de pantalla: coma decimal y, si [group], miles con espacio.
  /// Conserva la escala original ("0,80", "23,55").
  String format({bool group = false}) {
    final c = toCanonical();
    final neg = c.startsWith('-');
    final parts = (neg ? c.substring(1) : c).split('.');
    var ip = parts[0];
    if (group) {
      ip = ip.replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ' ');
    }
    return '${neg ? '-' : ''}$ip${parts.length > 1 ? ',${parts[1]}' : ''}';
  }

  /// Dinero: "$35 770", "-$2 180", "$12,50". Los decimales salen solo si no son cero.
  String money() {
    final a = isNegative ? -this : this, t = a.format(group: true);
    return '${isNegative ? '-' : ''}\$${a.isInteger ? t.split(',').first : t}';
  }

  @override
  String toString() => format();
}
