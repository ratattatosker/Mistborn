import 'dec.dart';
import 'model.dart';

Dec _sum(Iterable<Dec> xs) => xs.fold(Dec.zero, (a, b) => a + b);

/// Cifras de un turno. Dinero de Venta = efectivo + gastos + reinversiones (8.2).
/// Es un importe agregado: nunca ventas por producto.
class ShiftTotals {
  final Dec? cash;
  final Dec expenses, reinvestments;
  const ShiftTotals(this.cash, this.expenses, this.reinvestments);

  /// null si el efectivo no está registrado: no se inventa un cero.
  Dec? get dineroVenta => cash == null ? null : cash! + expenses + reinvestments;
}

class DayTotals {
  final CommercialDate date;
  final ShiftTotals? morning, night;
  const DayTotals(this.date, this.morning, this.night);

  bool get complete => morning?.cash != null && night?.cash != null;
  List<ShiftKind> get missing => [
        if (morning?.cash == null) ShiftKind.matutino,
        if (night?.cash == null) ShiftKind.nocturno,
      ];

  /// Solo con ambos turnos; si falta uno, el acumulado es incompleto (10.2).
  Dec? get cash => complete ? morning!.cash! + night!.cash! : null;
  Dec? get dineroVenta => complete ? morning!.dineroVenta! + night!.dineroVenta! : null;
}

class Engine {
  static ShiftTotals shift(Shift s) => ShiftTotals(
      s.noActivity ? (s.cash ?? Dec.zero) : s.cash,
      _sum(s.expenses.map((e) => e.amount)),
      _sum(s.reinvestments.map((r) => r.amount)));

  static DayTotals day(Cycle c, CommercialDate d) {
    final m = c.shift(d, ShiftKind.matutino), n = c.shift(d, ShiftKind.nocturno);
    return DayTotals(d, m == null ? null : shift(m), n == null ? null : shift(n));
  }

  static List<DayTotals> days(Cycle c) => [for (final d in c.days) day(c, d)];

  /// Movimientos físicos de entrada efectivos de un turno, en orden:
  /// entradas + reinversiones no cubiertas por una entrada (contadas una vez).
  static List<({String productId, Dec qty, int order})> physicalIns(Shift s) {
    final out = [
      for (final e in s.entries) (productId: e.productId, qty: e.qty, order: e.order),
      for (final r in s.reinvestments)
        if (r.coveredByEntryId == null) (productId: r.productId, qty: r.qty, order: r.order),
    ];
    out.sort((a, b) => a.order.compareTo(b.order));
    return out;
  }

  /// Precio vigente de un producto en un instante. Un cambio en el mismo
  /// instante que una entrada se aplica antes que ella (9.2).
  static Dec priceAt(Product p, List<Shift> shifts, Instant at) {
    var price = p.initialPrice;
    final changes = <(Instant, PriceChange)>[
      for (final s in shifts)
        for (final pc in s.priceChanges)
          if (pc.productId == p.id) (Instant(s.date, s.kind, pc.order), pc),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    for (final (i, pc) in changes) {
      if (i.compareTo(at) <= 0) price = pc.newPrice;
    }
    return price;
  }

  /// Precio vigente al cierre: el último cambio del ciclo, o el inicial.
  static Dec closingPrice(Product p, Cycle c) =>
      priceAt(p, c.shifts, Instant(c.days.last, ShiftKind.nocturno, 1 << 30));

  /// Saldo teórico según movimientos registrados (6.5): referencia, NO
  /// existencia física. Devuelve null si no hay conteo físico de partida.
  static Dec? theoreticalBalance(String productId, Dec? lastCount, Iterable<Shift> after) {
    if (lastCount == null) return null;
    var b = lastCount;
    for (final s in after) {
      for (final i in physicalIns(s)) {
        if (i.productId == productId) b += i.qty;
      }
      for (final o in s.losses) {
        if (o.productId == productId) b -= o.qty;
      }
    }
    return b;
  }

  /// Diferencia = conteo físico − saldo teórico. Se presenta como
  /// "diferencia no explicada por movimientos registrados"; nunca como venta.
  static Dec? unexplainedDifference(Dec? physical, Dec? theoretical) =>
      physical == null || theoretical == null ? null : physical - theoretical;
}

/// Incidencia explicable (13): problema, evidencia, causa probable y solución.
class Issue {
  final String problem, evidence, cause, fix;
  final bool blocking;
  const Issue(this.problem, this.evidence, this.cause, this.fix, {this.blocking = false});
  @override
  String toString() => '$problem — $evidence';
}

class Reconciler {
  /// Compara cifras declaradas en la fuente con el cálculo del motor (8.7).
  static List<Issue> financial(Cycle c) {
    final issues = <Issue>[];
    for (final s in c.shifts) {
      final t = Engine.shift(s);
      final d = Engine.day(c, s.date);
      final where = '${s.date.ddmmyyyy} ${s.kind.label}';
      for (final f in s.reported) {
        final Dec? computed = switch ((f.concept, f.scope)) {
          ('dineroVenta', FigureScope.shift) => t.dineroVenta,
          ('dineroRecogido', FigureScope.shift) => t.cash,
          ('dineroVenta', FigureScope.day) => d.dineroVenta,
          ('dineroRecogido', FigureScope.day) => d.cash,
          _ => null,
        };
        if (computed == null) {
          issues.add(Issue('Cifra declarada sin cálculo comparable',
              '$where: ${f.concept} (${f.scope.name}) = ${f.value.money()}',
              'Falta un turno o el efectivo no está registrado',
              'Completar el turno que falta o revisar el alcance de la cifra'));
        } else if (computed != f.value) {
          issues.add(Issue('Cifra declarada distinta del cálculo',
              '$where: ${f.concept} (${f.scope.name}) declarado ${f.value.money()}, '
                  'calculado ${computed.money()}, diferencia ${(f.value - computed).money()}',
              'Error de transcripción, alcance mal asignado o dato que falta',
              'Revisar la fuente y corregir el dato, o confirmar la cifra declarada'));
        }
      }
      for (final u in s.unclassified.where((u) => u.concept == null)) {
        issues.add(Issue('Dato sin clasificar', '$where: "${u.label}: ${u.value}"',
            'La etiqueta no tiene semántica confirmada',
            'Mapear a un concepto, crear métrica, conservar como nota o dejar pendiente'));
      }
      for (final pc in s.priceChanges) {
        if (pc.countSnapshot != null && pc.snapshotMeaning == SnapshotMeaning.unconfirmed) {
          issues.add(Issue('Significado de cantidad en cambio de precio sin confirmar',
              '$where: ${pc.countSnapshot!.format()} junto al cambio de ${pc.oldPrice.money()} a ${pc.newPrice.money()}',
              'Puede ser el conteo físico total en ese instante',
              'Confirmar si es un conteo total; el cambio global se aplica igualmente'));
        }
        if (pc.oldPrice == pc.newPrice) {
          issues.add(Issue('Precio nuevo igual al anterior', '$where: ${pc.newPrice.money()}',
              'Cambio duplicado o sin efecto', 'Confirmar o eliminar el cambio'));
        }
      }
    }
    return issues;
  }

  /// Avisa si el precio anterior declarado no coincide con el vigente (9.4).
  static List<Issue> prices(Cycle c, Map<String, Product> catalog) {
    final issues = <Issue>[];
    for (final s in c.shifts) {
      for (final pc in s.priceChanges) {
        final p = catalog[pc.productId];
        if (p == null) continue;
        final before = Engine.priceAt(p, c.shifts, Instant(s.date, s.kind, pc.order - 1));
        if (before != pc.oldPrice) {
          issues.add(Issue('Precio anterior no coincide con el vigente',
              '${s.date.ddmmyyyy} ${s.kind.label} ${p.name}: declarado ${pc.oldPrice.money()}, vigente ${before.money()}',
              'Cambio previo no registrado o error en la fuente',
              'Revisar la línea temporal de precios del producto'));
        }
      }
    }
    return issues;
  }
}
