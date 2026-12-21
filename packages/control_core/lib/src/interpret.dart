import 'dec.dart';
import 'model.dart';
import 'report.dart';

/// Versión del intérprete; se guarda con cada importación.
const interpreterVersion = 2;

/// Producto del catálogo tal como lo ve el intérprete.
class CatalogEntry {
  final String id, name;
  final Dec price;
  const CatalogEntry(this.id, this.name, this.price);
}

/// Equivalencias confirmadas por el usuario (ámbito global).
/// [products]: texto normalizado → id de producto.
/// [concepts]: etiqueta normalizada → clave de concepto ([conceptLabels]).
class Lexicon {
  final Map<String, String> products, concepts;

  /// De dónde sale cada regla, por clave 'producto:<texto>' o 'concepto:<texto>'
  /// (p. ej. «de Ana», «para todos»). Se muestra al aplicarla.
  final Map<String, String> origin;
  const Lexicon({this.products = const {}, this.concepts = const {}, this.origin = const {}});

  String _from(String kind, String norm) {
    final o = origin['$kind:$norm'];
    return o == null ? '' : ' ($o)';
  }
}

/// Huella del formato de un mensaje: las etiquetas con importe fuera de
/// secciones, ordenadas, sin equivalencias aplicadas (no cambia al aprender).
/// Null si hay menos de dos: muy poca estructura para reconocer un formato.
String? formatKey(String text) {
  final labels = interpretMessage(text, catalog: const [], defaultYear: 2000).valueLabels.toSet().toList()..sort();
  return labels.length < 2 ? null : labels.join(' · ');
}

/// Conceptos a los que se puede asignar una etiqueta con valor.
/// Además: 'gasto' (gasto con la etiqueta como concepto) y 'nota:<Nombre>'.
const conceptLabels = {
  'efectivo': 'Efectivo del turno',
  'dv_turno': 'Dinero de Venta del turno (declarado)',
  'dv_dia': 'Dinero de Venta del día (acumulado declarado)',
  'recogido_dia': 'Dinero recogido del día (acumulado declarado)',
};

/// Expresiones reconocidas sin aprendizaje (las de la especificación).
const _builtinConcepts = {
  'efectivo': 'efectivo',
  'efectivo del turno': 'efectivo',
  'efectivo recogido': 'efectivo',
  'dinero de venta del turno': 'dv_turno',
  'dinero de venta del dia': 'dv_dia',
  'dinero de venta diario': 'dv_dia',
  'dinero de venta de los dos turnos': 'dv_dia',
  'dinero de venta agregado de los dos turnos': 'dv_dia',
  'dinero recogido del dia': 'recogido_dia',
  'dinero recogido diario': 'recogido_dia',
};

/// Etiquetas conocidas cuyo alcance (turno o día) no se puede deducir.
const _scopeAmbiguous = {'dinero de venta': 'dv', 'dinero recogido': 'recogido'};

enum DraftKind { entrada, baja, gasto, reinversion, precio, efectivo, reportado, trabajador, nota }

/// Duda que impide (o no) confirmar una línea.
enum Doubt {
  none,
  product, // producto sin identificar: bloquea
  label, // etiqueta desconocida: se guarda como pendiente si no se resuelve
  scope, // ¿turno o día?: bloquea
  coverage, // ¿reinversión incluida en una entrada?: bloquea
  conflict, // contradice un dato ya registrado: bloquea
  duplicate, // parece repetir un dato ya registrado: excluida por defecto
}

const blockingDoubts = {Doubt.product, Doubt.scope, Doubt.coverage, Doubt.conflict};

/// Registro provisional extraído de una línea. Mutable: la revisión humana
/// lo corrige antes de confirmar.
class Draft {
  final int line;
  final String raw;
  DraftKind kind;
  String? productText, productId;
  String? altProductText; // texto con el paréntesis final, p. ej. «Peter (60)»
  List<CatalogEntry> candidates = const [];
  Dec? qty, amount, oldPrice, newPrice, count, hintPrice;
  String? label; // etiqueta original (concepto de gasto, nota o etiqueta desconocida)
  String? concept; // concepto clasificado de una nota
  String? text; // valor de texto (trabajador, nota)
  FigureScope? scope;
  String? reportedConcept; // dineroVenta | dineroRecogido
  String? scopeFamily; // dv | recogido, mientras la duda de alcance siga abierta
  Draft? coveredBy; // reinversión incluida en esa entrada del mismo mensaje
  bool coverageDecided = false;
  Doubt doubt = Doubt.none;
  bool include = true;
  String? why; // regla aplicada o motivo de la duda

  Draft(this.line, this.raw, this.kind);

  bool get blocking => include && blockingDoubts.contains(doubt);
}

class MessageDraft {
  final String source;
  CommercialDate? date;
  ShiftKind? kind;
  String? sender;
  DateTime? received;
  final List<Draft> items;
  final List<String> warnings;
  final List<String> valueLabels = []; // etiquetas con importe fuera de secciones (normalizadas)
  MessageDraft(this.source, this.items, this.warnings);

  List<Draft> get blocking => [for (final d in items) if (d.blocking) d];
}

// ---------------- Léxico de líneas ----------------

const _num = r'(\d{1,3}(?:[ .\u00A0]\d{3})+(?:,\d+)?|\d+(?:[.,]\d+)?)';
final _whatsapp = RegExp(
    r'^\[?(\d{1,2})/(\d{1,2})/(\d{2,4}),?\s+(\d{1,2}):(\d{2})(?::\d{2})?\s*(?:[ap]\.?\s?m\.?)?\]?\s*(?:-\s*)?([^:\[\]]{1,40}):\s?(.*)$',
    caseSensitive: false);
final _date = RegExp(r'\b(\d{1,2})/(\d{1,2})(?:/(\d{2,4}))?\b');
final _turnM = RegExp(r'\b(matutino|manana)\b');
final _turnN = RegExp(r'\b(nocturno|noche)\b');
final _anyNumber = RegExp(r'\d');
final _workerAfterTurn =
    RegExp(r'\b(?:matutino|mañana|manana|nocturno|noche)\s+([^\d/:]{2,40})$', caseSensitive: false);

final _sections = <RegExp, DraftKind>{
  RegExp(r'^(entradas?|reposicion(es)?|repuestos?|llegaron|llego)\b\s*:?\s*'): DraftKind.entrada,
  RegExp(r'^(bajas?|perdidas?|rotos?|vencidos?)\b\s*:?\s*'): DraftKind.baja,
  RegExp(r'^(gastos?)\b\s*:?\s*'): DraftKind.gasto,
  RegExp(r'^(reinversion(es)?|reinvertido|reinversiones)\b\s*:?\s*'): DraftKind.reinversion,
  RegExp(r'^(cambios? de precios?|cambios?|precios?)\b\s*:?\s*'): DraftKind.precio,
};

final _hint = RegExp(r'\s*\(\s*(?:precio\s*)?\$?\s*' + _num + r'\s*\)\s*$', caseSensitive: false);
final _itemQtyFirst = RegExp(r'^' + _num + r'\s+(.+)$');
final _itemQtyLast = RegExp(r'^(.+?)\s*[:x×=-]\s*' + _num + r'$');
final _reinv = RegExp(r'^' + _num + r'\s+(.+?)\s+(?:por|en|=|:|-)\s*\$?\s*' + _num + r'$', caseSensitive: false);
final _reinvAmountFirst = RegExp(r'^\$?\s*' + _num + r'\s+en\s+' + _num + r'\s+(.+)$', caseSensitive: false);
final _moneyFirst = RegExp(r'^\$?\s*' + _num + r'\s+(\D.*)$');
final _money = RegExp(r'^(.*?[^\d\s$].*?)\s*[:=-]?\s*\$?\s*' + _num + r'$');
final _price = RegExp(
    r'^(.+?)\s*[:,-]?\s*(?:de\s+)?\$?\s*' + _num + r'\s*(?:a|->|→|=>)\s*\$?\s*' + _num +
        r'(?:\s*\(\s*(?:hay|habia|había|quedan)?\s*' + _num + r'\s*\))?$',
    caseSensitive: false);

String _clean(String s) => s.trim().replaceAll(RegExp(r'^[-•*·]\s*'), '').replaceAll(RegExp(r'[.;,]+$'), '').trim();

/// Interpreta un mensaje de turno pegado (texto libre o exportación de
/// WhatsApp). No calcula nada: propone registros y marca dudas.
MessageDraft interpretMessage(String text,
    {required List<CatalogEntry> catalog, Lexicon lexicon = const Lexicon(), required int defaultYear}) {
  final items = <Draft>[], warnings = <String>[];
  final md = MessageDraft(text, items, warnings);
  DraftKind? section;
  final dates = <CommercialDate>{};

  final rawLines = text.split(RegExp(r'\r?\n'));
  for (var i = 0; i < rawLines.length; i++) {
    var line = rawLines[i];
    final wa = _whatsapp.firstMatch(line.trim());
    if (wa != null) {
      md.sender ??= wa.group(6)!.trim();
      if (md.received == null) {
        var y = int.parse(wa.group(3)!);
        if (y < 100) y += 2000;
        md.received = DateTime(y, int.parse(wa.group(2)!), int.parse(wa.group(1)!), int.parse(wa.group(4)!),
            int.parse(wa.group(5)!));
      }
      line = wa.group(7)!;
    }
    // Varias frases en una línea ("Gasto: … Reinversión: …").
    for (final sentence in line.split(RegExp(r'\.\s+(?=[A-ZÁÉÍÓÚÑ])'))) {
      final s = _clean(sentence);
      if (s.isEmpty) continue;
      final n = normalizeKey(s);

      // Encabezado con fecha y/o turno.
      final dm = _date.firstMatch(n);
      final isTurnOnly = dm == null && (_turnM.hasMatch(n) || _turnN.hasMatch(n)) && !_anyNumber.hasMatch(n);
      if (dm != null && !_money.hasMatch(s.replaceAll(_date, '').trim()) || isTurnOnly) {
        if (dm != null) {
          var y = dm.group(3) != null ? int.parse(dm.group(3)!) : (md.received?.year ?? defaultYear);
          if (y < 100) y += 2000;
          final d = CommercialDate(y, int.parse(dm.group(2)!), int.parse(dm.group(1)!));
          dates.add(d);
          md.date ??= d;
        }
        if (_turnM.hasMatch(n)) md.kind ??= ShiftKind.matutino;
        if (_turnN.hasMatch(n)) md.kind ??= ShiftKind.nocturno;
        // «Entradas 21/12/26 Matutino Isabel»: abre Entradas y nombra al trabajador.
        section = _sections.entries.where((e) => e.key.hasMatch(n)).firstOrNull?.value;
        final w = _workerAfterTurn.firstMatch(s);
        if (w != null) {
          items.add(Draft(i + 1, s, DraftKind.trabajador)..text = w.group(1)!.trim());
        }
        continue;
      }

      // Etiqueta conocida con valor: corta cualquier sección abierta.
      final mm = _money.firstMatch(s);
      if (mm != null && _conceptFor(normalizeKey(mm.group(1)!), lexicon) != null) {
        section = null;
        md.valueLabels.add(normalizeKey(mm.group(1)!));
        items.add(_valueDraft(i + 1, s, mm.group(1)!.trim(), Dec.parse(mm.group(2)!), lexicon));
        continue;
      }

      // Inicio de sección, quizá con contenido en la misma línea.
      DraftKind? sec;
      var rest = s;
      for (final e in _sections.entries) {
        final m = e.key.firstMatch(n);
        if (m != null) {
          sec = e.value;
          rest = _clean(s.substring(_offsetAfter(s, m.group(0)!)));
          break;
        }
      }
      if (sec != null) {
        section = sec;
        if (rest.isEmpty) continue;
      }

      if (section != null) {
        final parts = rest.split(RegExp(r';|,\s+(?=\d)'));
        for (final part in parts) {
          final p = _clean(part);
          if (p.isEmpty) continue;
          items.add(_sectionDraft(i + 1, s, section, p) ?? (Draft(i + 1, p, DraftKind.nota)..label = p));
        }
        continue;
      }

      if (mm != null) {
        md.valueLabels.add(normalizeKey(mm.group(1)!));
        items.add(_valueDraft(i + 1, s, mm.group(1)!.trim(), Dec.parse(mm.group(2)!), lexicon));
        continue;
      }
      // Sin interpretación: se conserva como nota pendiente.
      items.add(Draft(i + 1, s, DraftKind.nota)
        ..label = s
        ..doubt = Doubt.label
        ..why = 'Línea sin interpretar: se conservará como dato sin clasificar');
    }
  }
  if (dates.length > 1) {
    warnings.add('El texto menciona varias fechas (${dates.map((d) => d.ddmmyyyy).join(', ')}): se usa la primera.');
  }
  for (final d in items) {
    _resolveProduct(d, catalog, lexicon);
  }
  refreshCoverage(md);
  return md;
}

/// Desplazamiento en el texto original equivalente al prefijo normalizado.
int _offsetAfter(String original, String normalizedPrefix) {
  for (var k = 0; k <= original.length; k++) {
    if (normalizeKey(original.substring(0, k)).length >= normalizedPrefix.trim().length &&
        normalizeKey(original.substring(0, k)).startsWith(normalizedPrefix.trim())) {
      return k;
    }
  }
  return original.length;
}

String? _conceptFor(String norm, Lexicon lx) =>
    lx.concepts[norm] ?? _builtinConcepts[norm] ?? (_scopeAmbiguous.containsKey(norm) ? 'ambiguo' : null);

Draft _valueDraft(int line, String raw, String label, Dec value, Lexicon lx) {
  final d = Draft(line, raw, DraftKind.nota)
    ..label = label
    ..amount = value;
  final norm = normalizeKey(label);
  final learned = lx.concepts.containsKey(norm);
  final key = lx.concepts[norm] ?? _builtinConcepts[norm];
  if (key != null) {
    applyConcept(d, key);
    d.why = learned
        ? 'Equivalencia aprendida${lx._from('concepto', norm)}: «$label»'
        : 'Expresión reconocida: «$label»';
  } else if (_scopeAmbiguous.containsKey(norm)) {
    d
      ..kind = DraftKind.reportado
      ..scopeFamily = _scopeAmbiguous[norm]
      ..doubt = Doubt.scope
      ..why = '«$label» puede ser del turno o del día';
  } else {
    d
      ..text = _money.firstMatch(raw)?.group(2) ?? value.format() // valor tal cual aparece
      ..doubt = Doubt.label
      ..why = 'Etiqueta desconocida «$label»: se conservará sin clasificar si no se indica qué es';
  }
  return d;
}

/// Asigna un concepto a una línea con etiqueta y valor (regla o respuesta).
void applyConcept(Draft d, String key) {
  d
    ..doubt = Doubt.none
    ..scopeFamily = null
    ..concept = null
    ..scope = null
    ..reportedConcept = null;
  switch (key) {
    case 'efectivo':
      d.kind = DraftKind.efectivo;
    case 'dv_turno':
      d
        ..kind = DraftKind.reportado
        ..reportedConcept = 'dineroVenta'
        ..scope = FigureScope.shift;
    case 'dv_dia':
      d
        ..kind = DraftKind.reportado
        ..reportedConcept = 'dineroVenta'
        ..scope = FigureScope.day;
    case 'recogido_dia':
      d
        ..kind = DraftKind.reportado
        ..reportedConcept = 'dineroRecogido'
        ..scope = FigureScope.day;
    case 'gasto':
      d.kind = DraftKind.gasto;
    case 'trabajador':
      d
        ..kind = DraftKind.trabajador
        ..text = d.raw.contains(':') ? d.raw.split(':').skip(1).join(':').trim() : d.text;
    default:
      if (key.startsWith('nota:')) {
        d
          ..kind = DraftKind.nota
          ..concept = key.substring(5)
          ..text = d.text ?? d.amount?.format();
      }
  }
}

Draft? _sectionDraft(int line, String raw, DraftKind sec, String p) {
  switch (sec) {
    case DraftKind.entrada || DraftKind.baja:
      Dec? hint;
      var body = p;
      final h = _hint.firstMatch(body);
      if (h != null) {
        hint = Dec.parse(h.group(1)!);
        body = body.substring(0, h.start).trim();
      }
      final a = _itemQtyFirst.firstMatch(body), b = _itemQtyLast.firstMatch(body);
      if (a == null && b == null) return null;
      final full = _itemQtyFirst.firstMatch(p);
      return Draft(line, p, sec)
        ..qty = Dec.parse(a != null ? a.group(1)! : b!.group(2)!)
        ..productText = (a != null ? a.group(2)! : b!.group(1)!).trim()
        ..altProductText = hint != null && full != null ? full.group(2)!.trim() : null
        ..hintPrice = hint;
    case DraftKind.reinversion:
      // «5460 en 42 Pastel de Guayaba (200)»: dinero, cantidad, producto.
      var body = p;
      Dec? hint;
      final h = _hint.firstMatch(body);
      if (h != null) {
        hint = Dec.parse(h.group(1)!);
        body = body.substring(0, h.start).trim();
      }
      final f = _reinvAmountFirst.firstMatch(body);
      if (f != null) {
        final full = _reinvAmountFirst.firstMatch(p);
        return Draft(line, p, sec)
          ..amount = Dec.parse(f.group(1)!)
          ..qty = Dec.parse(f.group(2)!)
          ..productText = f.group(3)!.trim()
          ..altProductText = hint != null && full != null ? full.group(3)!.trim() : null
          ..hintPrice = hint;
      }
      final m = _reinv.firstMatch(p);
      if (m == null) return null;
      return Draft(line, p, sec)
        ..qty = Dec.parse(m.group(1)!)
        ..productText = m.group(2)!.trim()
        ..amount = Dec.parse(m.group(3)!);
    case DraftKind.gasto:
      // «Frank: 500» o «1980 Prehorneo (Andrés)».
      final m = _money.firstMatch(p) ?? _moneyFirst.firstMatch(p);
      if (m == null) return null;
      final first = !_money.hasMatch(p);
      return Draft(line, p, sec)
        ..label = m.group(first ? 2 : 1)!.trim()
        ..amount = Dec.parse(m.group(first ? 1 : 2)!);
    case DraftKind.precio:
      final m = _price.firstMatch(p);
      if (m == null) return null;
      return Draft(line, p, sec)
        ..productText = m.group(1)!.trim()
        ..oldPrice = Dec.parse(m.group(2)!)
        ..newPrice = Dec.parse(m.group(3)!)
        ..count = m.group(4) == null ? null : Dec.parse(m.group(4)!);
    default:
      return null;
  }
}

Set<String> _tokens(String s) => {for (final t in normalizeKey(s).split(RegExp(r'[^a-z0-9]+'))) if (t.length > 2) t};

/// Palabras parecidas: iguales, una prefijo de otra («yogur»/«yogurt»,
/// «mediana»/«medianas») o con una sola letra de diferencia («freegells»).
bool _similar(String a, String b) {
  if (a == b || a.startsWith(b) || b.startsWith(a)) return true;
  if (a.length < 5 || b.length < 5 || (a.length - b.length).abs() > 1) return false;
  var i = 0, j = 0, edits = 0;
  while (i < a.length && j < b.length) {
    if (a[i] == b[j]) {
      i++;
      j++;
      continue;
    }
    if (++edits > 1) return false;
    if (a.length > b.length) {
      i++;
    } else if (b.length > a.length) {
      j++;
    } else {
      i++;
      j++;
    }
  }
  return edits + (a.length - i) + (b.length - j) <= 1;
}

int _overlap(Set<String> a, Set<String> b) => a.where((x) => b.any((y) => _similar(x, y))).length;

/// Identifica el producto solo con evidencia suficiente: nombre exacto
/// (normalizado) o alias confirmado. Si no, deja candidatos y pregunta.
void _resolveProduct(Draft d, List<CatalogEntry> catalog, Lexicon lx) {
  if (d.productText == null || d.productId != null) return;
  final norm = normalizeKey(d.productText!);
  final alias = lx.products[norm];
  if (alias != null && catalog.any((c) => c.id == alias)) {
    d
      ..productId = alias
      ..why = 'Alias aprendido${lx._from('producto', norm)}: «${d.productText}»';
    return;
  }
  if (d.altProductText != null) {
    final full = catalog.where((c) => normalizeKey(c.name) == normalizeKey(d.altProductText!)).toList();
    if (full.length == 1) {
      d
        ..productId = full.single.id
        ..productText = d.altProductText;
      return;
    }
  }
  final exact = catalog.where((c) => normalizeKey(c.name) == norm).toList();
  if (exact.length == 1 && (d.hintPrice == null || exact.single.price == d.hintPrice)) {
    d.productId = exact.single.id;
    return;
  }
  final tk = _tokens(d.productText!);
  final scored = <(CatalogEntry, int)>[
    for (final c in exact.isNotEmpty ? exact : catalog)
      if (exact.isNotEmpty || _overlap(tk, _tokens(c.name)) > 0 || _stemMatch(c.name, d.productText!))
        (c, _overlap(tk, _tokens(c.name)))
  ]..sort((a, b) => b.$2.compareTo(a.$2));
  var cands = [for (final s in scored.take(6)) s.$1];
  if (d.hintPrice != null && cands.any((c) => c.price == d.hintPrice)) {
    cands = [...cands.where((c) => c.price == d.hintPrice), ...cands.where((c) => c.price != d.hintPrice)];
  }
  d
    ..candidates = cands
    ..doubt = Doubt.product
    ..why = cands.isEmpty
        ? 'Ningún producto del catálogo se parece a «${d.productText}»'
        : exact.length > 1
            ? 'Hay ${exact.length} productos llamados «${d.productText}»'
            : '«${d.productText}» no coincide exactamente con ningún producto';
}

bool _stemMatch(String a, String b) {
  String stem(String s) => normalizeKey(s).replaceAll(RegExp(r'(es|s)\b'), '');
  return stem(a) == stem(b);
}

/// Asigna un producto a todas las líneas con el mismo texto (corrección
/// agrupada, 12.4.1). Devuelve cuántas cambiaron.
int assignProduct(MessageDraft md, String productText, String productId) {
  final norm = normalizeKey(productText);
  var n = 0;
  for (final d in md.items) {
    if (d.productText != null && normalizeKey(d.productText!) == norm) {
      d
        ..productId = productId
        ..candidates = const []
        ..why = 'Elegido por el usuario';
      if (d.doubt == Doubt.product) d.doubt = Doubt.none;
      n++;
    }
  }
  refreshCoverage(md);
  return n;
}

/// Reinversión con una entrada del mismo producto en el mensaje: hay que
/// decidir si es la misma mercancía (6.4). Sin entrada, la reinversión es
/// la entrada física y no hay duda.
void refreshCoverage(MessageDraft md) {
  for (final r in md.items.where((d) => d.kind == DraftKind.reinversion && d.productId != null)) {
    if (r.coverageDecided) continue;
    final hasEntry = md.items.any((e) => e.kind == DraftKind.entrada && e.include && e.productId == r.productId);
    if (hasEntry) {
      r
        ..doubt = Doubt.coverage
        ..why = 'Hay una entrada del mismo producto: ¿esta reinversión ya está incluida en ella?';
    } else if (r.doubt == Doubt.coverage) {
      r.doubt = Doubt.none;
    }
  }
}

/// Marca líneas que repiten datos ya registrados en el turno o que lo
/// contradicen (efectivo distinto).
void checkAgainstShift(MessageDraft md, Shift existing) {
  bool same(Dec? a, Dec? b) => a != null && b != null && a == b;
  for (final d in md.items) {
    if (d.doubt != Doubt.none) continue;
    final dup = switch (d.kind) {
      DraftKind.entrada => existing.entries.any((e) => e.productId == d.productId && same(e.qty, d.qty)),
      DraftKind.baja => existing.losses.any((e) => e.productId == d.productId && same(e.qty, d.qty)),
      DraftKind.gasto => existing.expenses
          .any((e) => normalizeKey(e.concept) == normalizeKey(d.label ?? '') && same(e.amount, d.amount)),
      DraftKind.reinversion =>
        existing.reinvestments.any((e) => e.productId == d.productId && same(e.qty, d.qty) && same(e.amount, d.amount)),
      DraftKind.precio => existing.priceChanges.any((e) => e.productId == d.productId && same(e.newPrice, d.newPrice)),
      _ => false,
    };
    if (dup) {
      d
        ..doubt = Doubt.duplicate
        ..include = false
        ..why = 'Ya está registrado en este turno: se excluye salvo que lo marques';
    } else if (d.kind == DraftKind.efectivo && existing.cash != null) {
      if (existing.cash == d.amount) {
        d
          ..doubt = Doubt.duplicate
          ..include = false
          ..why = 'El efectivo ya está registrado con el mismo valor';
      } else {
        d
          ..doubt = Doubt.conflict
          ..why = 'El turno ya tiene efectivo ${existing.cash!.money()}: ¿sustituir por ${d.amount!.money()}?';
      }
    }
  }
}

/// Turno resultante de añadir el borrador al turno existente. Sirve para la
/// vista previa: los cálculos salen del mismo motor que el resto de la app.
/// Los cambios de precio del mensaje se aplican antes que sus entradas.
Shift previewShift(Shift existing, MessageDraft md) {
  final inc = md.items.where((d) => d.include && !d.blocking).toList();
  final base = existing.entries.length + existing.losses.length + existing.reinvestments.length +
      existing.priceChanges.length + 1000000;
  int ord(Draft d) => base + d.line * 100 + md.items.indexOf(d) % 100;
  Draft? cash;
  for (final d in inc.where((d) => d.kind == DraftKind.efectivo)) {
    cash = d;
  }
  final worker = inc.where((d) => d.kind == DraftKind.trabajador).map((d) => d.text).lastOrNull;
  return Shift(existing.date, existing.kind,
      worker: worker ?? existing.worker,
      cash: cash?.amount ?? existing.cash,
      noActivity: existing.noActivity && inc.isEmpty,
      entries: [
        ...existing.entries,
        for (final d in inc.where((d) => d.kind == DraftKind.entrada)) StockIn('L${d.line}:${md.items.indexOf(d)}', d.productId!, d.qty!, order: ord(d)),
      ],
      losses: [
        ...existing.losses,
        for (final d in inc.where((d) => d.kind == DraftKind.baja)) StockOut(d.productId!, d.qty!, order: ord(d)),
      ],
      expenses: [
        ...existing.expenses,
        for (final d in inc.where((d) => d.kind == DraftKind.gasto)) Expense(d.label!, d.amount!),
      ],
      reinvestments: [
        ...existing.reinvestments,
        for (final d in inc.where((d) => d.kind == DraftKind.reinversion))
          Reinvestment(d.productId!, d.qty!, d.amount!,
              coveredByEntryId: d.coveredBy == null ? null : 'L${d.coveredBy!.line}:${md.items.indexOf(d.coveredBy!)}',
              order: ord(d)),
      ],
      priceChanges: [
        ...existing.priceChanges,
        for (final d in inc.where((d) => d.kind == DraftKind.precio))
          PriceChange(d.productId!, d.oldPrice!, d.newPrice!,
              order: base, countSnapshot: d.count, snapshotMeaning: SnapshotMeaning.confirmed),
      ],
      unclassified: [
        ...existing.unclassified,
        for (final d in inc.where((d) => d.kind == DraftKind.nota))
          RawField(d.label ?? d.raw, d.text ?? d.amount?.format() ?? '', concept: d.concept),
      ],
      reported: [
        ...existing.reported,
        for (final d in inc.where((d) => d.kind == DraftKind.reportado && d.scope != null))
          ReportedFigure(d.reportedConcept!, d.scope!, d.amount!),
      ]);
}
