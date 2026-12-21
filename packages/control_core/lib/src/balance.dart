import 'dec.dart';
import 'engine.dart';
import 'model.dart';

/// Cuadre de caja y de inventario (D-11): lo que debería haber según las
/// ventas anotadas y según el conteo de inventario.

Dec _sum(Iterable<Dec> xs) => xs.fold(Dec.zero, (a, b) => a + b);

/// Caja de un turno según sus ventas anotadas.
class ShiftCash {
  /// Dinero de las ventas anotadas, cada una a su precio vigente.
  final Dec noted;

  /// Lo que debería haber en caja: ventas anotadas − gastos − reinversiones.
  final Dec expected;

  /// Efectivo contado (null si no se registró).
  final Dec? cash;
  final bool hasSales;
  const ShiftCash(this.noted, this.expected, this.cash, this.hasSales);

  /// Efectivo − esperado: positivo sobra, negativo falta. Null sin efectivo
  /// o sin ventas anotadas.
  Dec? get difference => cash == null || !hasSales ? null : cash! - expected;

  static ShiftCash of(Shift s, Map<String, Product> catalog, List<Shift> all) {
    final noted = _sum([
      for (final v in s.sales)
        if (catalog[v.productId] != null)
          v.qty * Engine.priceAt(catalog[v.productId]!, all, Instant(s.date, s.kind, v.order))
    ]);
    final t = Engine.shift(s);
    return ShiftCash(noted, noted - t.expenses - t.reinvestments, t.cash, s.sales.isNotEmpty);
  }
}

/// Una fila del análisis de inventario de un producto en el ciclo.
class InventoryLine {
  final Product product;
  final Dec opening, ins, losses, closing;

  /// Lo que salió: inicial + entradas − bajas − final.
  final Dec sold;

  /// Ventas anotadas del producto en el ciclo.
  final Dec noted;

  /// Lo que salió valorado a su precio. Si un cambio de precio no trae el
  /// conteo de ese momento, el reparto entre precios es estimado.
  final Dec money;
  final bool estimated;
  const InventoryLine(this.product, this.opening, this.ins, this.losses, this.closing, this.sold, this.noted,
      this.money, this.estimated);

  /// Salió pero no se anotó.
  Dec get unnoted => sold - noted;
}

/// Cuadre del ciclo por inventario.
class CycleBalance {
  final List<InventoryLine> lines;

  /// Dinero que debería haber entrado según el inventario.
  final Dec expected;

  /// Dinero de Venta registrado (efectivo + gastos + reinversiones).
  final Dec dineroVenta;

  /// Turnos sin efectivo: el Dinero de Venta está incompleto.
  final int shiftsWithoutCash;
  const CycleBalance(this.lines, this.expected, this.dineroVenta, this.shiftsWithoutCash);

  /// Positivo: sobra dinero; negativo: falta.
  Dec get difference => dineroVenta - expected;

  /// [products] con el precio vigente al abrir el ciclo.
  static CycleBalance of(Cycle c, List<Product> products) {
    final lines = <InventoryLine>[];
    for (final p in products) {
      final l = _line(c, p);
      if (l != null) lines.add(l);
    }
    var dv = Dec.zero;
    var missing = 0;
    for (final s in c.shifts) {
      final t = Engine.shift(s);
      if (t.dineroVenta == null) {
        missing++;
        dv += t.expenses + t.reinvestments;
      } else {
        dv += t.dineroVenta!;
      }
    }
    return CycleBalance(lines, _sum(lines.map((l) => l.money)), dv, missing);
  }

  static InventoryLine? _line(Cycle c, Product p) {
    final opening = c.openingCount[p.id] ?? Dec.zero;
    final closing = c.finalCount[p.id] ?? Dec.zero;
    var ins = Dec.zero, losses = Dec.zero, noted = Dec.zero;
    // Eventos en orden: cambios de precio cortan tramos.
    final events = <(Instant, int, Dec, PriceChange?)>[]; // kind: 0 precio, 1 entrada, 2 baja
    for (final s in c.shifts) {
      for (final pc in s.priceChanges) {
        if (pc.productId == p.id) events.add((Instant(s.date, s.kind, pc.order), 0, Dec.zero, pc));
      }
      for (final i in Engine.physicalIns(s)) {
        if (i.productId == p.id) events.add((Instant(s.date, s.kind, i.order), 1, i.qty, null));
      }
      for (final o in s.losses) {
        if (o.productId == p.id) events.add((Instant(s.date, s.kind, o.order), 2, o.qty, null));
      }
      for (final v in s.sales) {
        if (v.productId == p.id) noted += v.qty;
      }
    }
    events.sort((a, b) {
      final t = a.$1.compareTo(b.$1);
      return t != 0 ? t : a.$2.compareTo(b.$2);
    });
    final startPrice = Engine.priceAt(p, c.shifts, Instant(c.days.first, ShiftKind.matutino, -1));
    if (opening.isZero && closing.isZero && events.isEmpty && noted.isZero) return null;

    var balance = opening, price = startPrice, money = Dec.zero, estimated = false;
    for (final (_, kind, qty, pc) in events) {
      switch (kind) {
        case 1:
          balance += qty;
          ins += qty;
        case 2:
          balance -= qty;
          losses += qty;
        default:
          if (pc!.countSnapshot != null && pc.snapshotMeaning == SnapshotMeaning.confirmed) {
            money += (balance - pc.countSnapshot!) * price;
            balance = pc.countSnapshot!;
          } else {
            // Sin conteo en el cambio: lo salido hasta aquí se cobra al precio siguiente.
            estimated = true;
          }
          price = pc.newPrice;
      }
    }
    money += (balance - closing) * price;
    final sold = opening + ins - losses - closing;
    return InventoryLine(p, opening, ins, losses, closing, sold, noted, money, estimated);
  }
}

/// Una posible venta olvidada: productos y cantidades cuyo importe suma
/// exactamente la diferencia.
class Suggestion {
  final List<({Product product, Dec qty})> items;
  const Suggestion(this.items);
  int get pieces => items.length;
}

int _cents(Dec d) {
  final c = (d * Dec.int(100)).div(Dec.int(1), 0);
  return int.parse(c.toCanonical());
}

/// Combinaciones exactas de hasta tres productos (con repetición de un
/// mismo producto en pasos de su unidad) que suman [diff]. Ordenadas por
/// menos productos, menos unidades y más vendidos ([weight]). Máximo [limit].
List<Suggestion> suggestForgotten(Dec diff, List<({Product product, Dec price})> catalog,
    {Map<String, num> weight = const {}, int limit = 5}) {
  final target = _cents(diff);
  if (target <= 0) return const [];
  final items = [
    for (final c in catalog)
      if (!(c.price * c.product.unit).isZero && !(c.price * c.product.unit).isNegative)
        (p: c.product, u: _cents(c.price * c.product.unit))
  ]..sort((a, b) => (weight[b.p.id] ?? 0).compareTo(weight[a.p.id] ?? 0));
  final found = <(List<(int, int)>, int, num)>[]; // (índice, pasos), pasos totales, peso
  num w(int i) => weight[items[i].p.id] ?? 0;
  void add(List<(int, int)> combo) =>
      found.add((combo, combo.fold(0, (a, x) => a + x.$2), combo.fold<num>(0, (a, x) => a + w(x.$1))));

  for (var i = 0; i < items.length; i++) {
    if (target % items[i].u == 0) add([(i, target ~/ items[i].u)]);
  }
  final top2 = items.length < 30 ? items.length : 30;
  for (var i = 0; i < top2; i++) {
    for (var n1 = 1; n1 * items[i].u < target && n1 <= 200; n1++) {
      final rem = target - n1 * items[i].u;
      for (var j = i + 1; j < top2; j++) {
        if (rem % items[j].u == 0) add([(i, n1), (j, rem ~/ items[j].u)]);
      }
    }
  }
  final top3 = items.length < 15 ? items.length : 15;
  for (var i = 0; i < top3; i++) {
    for (var n1 = 1; n1 * items[i].u < target && n1 <= 40; n1++) {
      for (var j = i + 1; j < top3; j++) {
        for (var n2 = 1; n1 * items[i].u + n2 * items[j].u < target && n2 <= 40; n2++) {
          final rem = target - n1 * items[i].u - n2 * items[j].u;
          for (var k = j + 1; k < top3; k++) {
            if (rem % items[k].u == 0 && rem ~/ items[k].u <= 40) add([(i, n1), (j, n2), (k, rem ~/ items[k].u)]);
          }
        }
      }
    }
  }
  found.sort((a, b) {
    final c = a.$1.length.compareTo(b.$1.length);
    if (c != 0) return c;
    final d = a.$2.compareTo(b.$2);
    return d != 0 ? d : b.$3.compareTo(a.$3);
  });
  return [
    for (final f in found.take(limit))
      Suggestion([for (final (i, n) in f.$1) (product: items[i].p, qty: items[i].p.unit * Dec.int(n))])
  ];
}
