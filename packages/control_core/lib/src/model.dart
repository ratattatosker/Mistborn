import 'dec.dart';

enum ShiftKind { matutino, nocturno }

extension ShiftKindLabel on ShiftKind {
  String get label => this == ShiftKind.matutino ? 'Matutino' : 'Nocturno';
}

/// Fecha comercial (sin hora). La fecha de recepción de un mensaje es otro dato.
class CommercialDate implements Comparable<CommercialDate> {
  final int year, month, day;
  const CommercialDate(this.year, this.month, this.day);

  String get ddmmyyyy =>
      '${day.toString().padLeft(2, '0')}/${month.toString().padLeft(2, '0')}/$year';

  @override
  int compareTo(CommercialDate o) =>
      (year * 10000 + month * 100 + day).compareTo(o.year * 10000 + o.month * 100 + o.day);

  @override
  bool operator ==(Object o) => o is CommercialDate && compareTo(o) == 0;
  @override
  int get hashCode => Object.hash(year, month, day);
}

/// Producto: la identidad es [id], nunca el nombre. En los informes el
/// nombre no cambia con la cantidad ("1 Caja", "26 Caja"): decisión del director.
class Product {
  final String id;
  final String name;
  final Dec initialPrice;
  final List<String> aliases;

  /// Lo que suma un toque al anotar una venta (Criollo: 0,05 = un cigarro).
  final Dec? step;
  const Product(this.id, this.name, this.initialPrice, {this.aliases = const [], this.step});

  Dec get unit => step ?? Dec.int(1);
}

/// Instante comercial: fecha, turno y orden del evento dentro del turno.
/// Dos eventos con el mismo instante: el cambio de precio va antes (9.2).
class Instant implements Comparable<Instant> {
  final CommercialDate date;
  final ShiftKind shift;
  final int order;
  const Instant(this.date, this.shift, this.order);

  @override
  int compareTo(Instant o) {
    final d = date.compareTo(o.date);
    if (d != 0) return d;
    final s = shift.index.compareTo(o.shift.index);
    return s != 0 ? s : order.compareTo(o.order);
  }
}

/// Entrada física de producto.
class StockIn {
  final String id;
  final String productId;
  final Dec qty;
  final int order;
  const StockIn(this.id, this.productId, this.qty, {this.order = 0});
}

/// Venta anotada a mano (D-11). El precio es el vigente en su instante.
class Sale {
  final String productId;
  final Dec qty;
  final int order;
  const Sale(this.productId, this.qty, {this.order = 0});
}

/// Baja / pérdida.
class StockOut {
  final String productId;
  final Dec qty;
  final int order;
  final String? cause;
  const StockOut(this.productId, this.qty, {this.order = 0, this.cause});
}

class Expense {
  final String concept;
  final Dec amount;
  const Expense(this.concept, this.amount);
}

/// Reinversión: dinero destinado a adquirir producto.
/// Si [coveredByEntryId] apunta a una [StockIn], la cantidad ya está contada
/// en esa entrada (6.4) y no suma stock otra vez. Si es null, la propia
/// reinversión es la entrada física (en [order]).
class Reinvestment {
  final String productId;
  final Dec qty;
  final Dec amount;
  final String? coveredByEntryId;
  final int order;
  const Reinvestment(this.productId, this.qty, this.amount,
      {this.coveredByEntryId, this.order = 0});
}

/// Significado de la cantidad que acompaña a un cambio de precio: conteo
/// físico total en ese instante (confirmado) o aún sin confirmar.
enum SnapshotMeaning { confirmed, unconfirmed }

/// Cambio global de precio: afecta a TODAS las unidades físicas existentes.
/// [countSnapshot] es solo informativo; puede faltar.
class PriceChange {
  final String productId;
  final Dec oldPrice, newPrice;
  final int order;
  final Dec? countSnapshot;
  final SnapshotMeaning snapshotMeaning;
  const PriceChange(this.productId, this.oldPrice, this.newPrice,
      {this.order = 0,
      this.countSnapshot,
      this.snapshotMeaning = SnapshotMeaning.unconfirmed});
}

/// Dato de la fuente fuera del modelo: se conserva tal cual.
/// Sin [concept] está pendiente de clasificar; con [concept] es una nota
/// clasificada (p. ej. "S" = Salario) que no entra en ningún cálculo.
class RawField {
  final String label;
  final String value;
  final String? concept;
  const RawField(this.label, this.value, {this.concept});
}

enum FigureScope { shift, day, cycle }

/// Cifra que la fuente declara (p. ej. "TV $38 840"): sirve para conciliar,
/// nunca se suma como operación.
class ReportedFigure {
  final String concept; // 'dineroVenta' | 'dineroRecogido'
  final FigureScope scope;
  final Dec value;
  const ReportedFigure(this.concept, this.scope, this.value);
}

class Shift {
  final CommercialDate date;
  final ShiftKind kind;
  final String? worker;
  final Dec? cash; // null = no registrado (no es cero)
  final bool noActivity;
  final List<StockIn> entries;
  final List<StockOut> losses;
  final List<Expense> expenses;
  final List<Reinvestment> reinvestments;
  final List<PriceChange> priceChanges;
  final List<RawField> unclassified;
  final List<ReportedFigure> reported;
  final List<Sale> sales;

  const Shift(this.date, this.kind,
      {this.worker,
      this.cash,
      this.noActivity = false,
      this.entries = const [],
      this.losses = const [],
      this.expenses = const [],
      this.reinvestments = const [],
      this.priceChanges = const [],
      this.unclassified = const [],
      this.reported = const [],
      this.sales = const []});

  bool get isRecorded => cash != null || noActivity;
}

/// Ciclo: días consecutivos con sus turnos (estándar 3 × 2).
class Cycle {
  final List<CommercialDate> days;
  final List<Shift> shifts;
  final Map<String, Dec> openingCount; // conteo físico inicial (puede faltar)
  final Map<String, Dec> finalCount; // conteo físico final confirmado
  const Cycle(this.days, this.shifts,
      {this.openingCount = const {}, this.finalCount = const {}});

  Shift? shift(CommercialDate d, ShiftKind k) {
    for (final s in shifts) {
      if (s.date == d && s.kind == k) return s;
    }
    return null;
  }
}
