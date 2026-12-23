import 'package:control_core/control_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/repo.dart';
import 'common.dart';
import 'style.dart';

/// Importar un mensaje de turno: pegar, revisar dudas en el mismo flujo,
/// ver la vista previa con el motor real y confirmar en una transacción.
class MessageImportScreen extends StatefulWidget {
  final Repo repo;
  final int cycleId;
  const MessageImportScreen(this.repo, this.cycleId, {super.key});
  @override
  State<MessageImportScreen> createState() => _MessageImportScreenState();
}

const _kindLabel = {
  DraftKind.entrada: 'Entrada',
  DraftKind.baja: 'Baja',
  DraftKind.gasto: 'Gasto',
  DraftKind.reinversion: 'Reinversión',
  DraftKind.precio: 'Precio',
  DraftKind.efectivo: 'Efectivo',
  DraftKind.reportado: 'Cifra declarada',
  DraftKind.trabajador: 'Trabajador',
  DraftKind.nota: 'Nota',
};

class _MessageImportScreenState extends State<MessageImportScreen> {
  final text = TextEditingController();
  MessageDraft? md;
  CycleView? cv;
  List<CatalogEntry> catalog = [];
  int? shiftId;
  DateTime? importedBefore;
  Repo get repo => widget.repo;

  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  String _name(String? id) => catalog.where((c) => c.id == id).map((c) => c.name).firstOrNull ?? '?';

  Future<void> _interpret() async {
    if (text.text.trim().isEmpty) return;
    final v = await repo.loadCycle(widget.cycleId);
    final ps = await repo.products(onlyActive: true);
    catalog = [for (final p in ps) CatalogEntry('${p.id}', p.name, await repo.currentPrice(p.id))];
    // Primera lectura sin equivalencias: remitente y formato no dependen de ellas.
    final base = interpretMessage(text.text, catalog: catalog, defaultYear: v.row.start.year);
    fmt = formatKey(text.text);
    final m = interpretMessage(text.text,
        catalog: catalog,
        lexicon: await repo.lexicon(person: base.sender, format: fmt),
        defaultYear: v.row.start.year);
    final target = v.shifts.where((s) => s.shift.date == m.date && s.shift.kind == m.kind).firstOrNull;
    importedBefore = await repo.alreadyImported(text.text);
    setState(() {
      cv = v;
      md = m;
      shiftId = target?.id;
    });
    if (target != null) _checkShift();
  }

  /// Vuelve a comparar con el turno destino (al cambiarlo, por ejemplo).
  void _checkShift() {
    final m = md!;
    for (final d in m.items) {
      if (d.doubt == Doubt.duplicate || d.doubt == Doubt.conflict) {
        d
          ..doubt = Doubt.none
          ..include = true;
      }
    }
    if (shiftId != null) checkAgainstShift(m, cv!.shifts.firstWhere((s) => s.id == shiftId).shift);
    setState(() {});
  }

  // ---------- Resolución de dudas ----------

  String? fmt; // huella del formato del mensaje (null si no hay estructura suficiente)

  /// Ámbito para recordar una respuesta: '' no recordar, 'persona', 'formato', 'todos'.
  String get _defaultScope => md!.sender != null ? 'persona' : 'todos';

  Widget _scopePicker(String original, String scope, ValueChanged<String> onChanged) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('¿Recordar «$original» para próximas importaciones?'),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: [
              const ButtonSegment(value: '', label: Text('No')),
              if (md!.sender != null) ButtonSegment(value: 'persona', label: Text('Solo ${md!.sender}')),
              if (fmt != null) const ButtonSegment(value: 'formato', label: Text('Este formato')),
              const ButtonSegment(value: 'todos', label: Text('Para todos')),
            ],
            selected: {scope},
            onSelectionChanged: (s) => onChanged(s.first),
          ),
          if (scope == 'formato')
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('Mensajes con las etiquetas: $fmt', style: Theme.of(context).textTheme.bodySmall),
            ),
        ]),
      );

  Future<void> _remember(String scope, String kind, String original, String target) async {
    if (scope.isEmpty) return;
    final person = scope == 'persona' ? md!.sender! : '', format = scope == 'formato' ? fmt! : '';
    final old = await repo.aliasTarget(kind, original, person: person, format: format);
    if (old != null && old != target && mounted) {
      final ok = await confirm(context, 'Regla en conflicto',
          'Ya hay una regla ${aliasScopeLabel(normalizeKey(person), format)}: «$original» = ${_ruleTarget(kind, old)}.\n'
          '¿La sustituyes por ${_ruleTarget(kind, target)}?',
          ok: 'Sustituir');
      if (!ok) return;
    }
    await repo.learnAlias(kind, original, target, person: person, format: format);
  }

  String _ruleTarget(String kind, String t) => kind == 'producto' ? _name(t) : (conceptLabels[t] ?? t);

  Future<void> _chooseProduct(Draft d) async {
    var scope = _defaultScope;
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ListTile(title: Text('¿Qué producto es «${d.productText}»?'), subtitle: Text(d.raw)),
            for (final c in d.candidates)
              ListTile(
                title: Text(c.name),
                trailing: Text(c.price.money()),
                onTap: () => Navigator.pop(ctx, c.id),
              ),
            ListTile(
              leading: const Icon(Icons.search),
              title: const Text('Buscar en el catálogo…'),
              onTap: () async {
                final p = await pickProduct(ctx, repo);
                if (p != null && ctx.mounted) Navigator.pop(ctx, '${p.id}');
              },
            ),
            _scopePicker(d.productText!, scope, (s) => setS(() => scope = s)),
          ]),
        ),
      ),
    );
    if (picked == null) return;
    assignProduct(md!, d.productText!, picked);
    await _remember(scope, 'producto', d.productText!, picked);
    _checkShift();
  }

  Future<void> _chooseConcept(Draft d) async {
    final label = d.label ?? d.raw;
    final hasValue = d.amount != null;
    var scope = _defaultScope;
    final key = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => SafeArea(
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              ListTile(title: Text('¿Qué es «$label»?'), subtitle: Text('Línea ${d.line}: ${d.raw}')),
              if (hasValue) ...[
                for (final e in conceptLabels.entries)
                  ListTile(title: Text(e.value), onTap: () => Navigator.pop(ctx, e.key)),
                ListTile(title: Text('Gasto «$label»'), onTap: () => Navigator.pop(ctx, 'gasto')),
              ],
              ListTile(
                title: const Text('Nota con nombre…'),
                subtitle: const Text('Se guarda, pero no entra en ningún cálculo'),
                onTap: () async {
                  final n = await askText(ctx, 'Nombre del dato', initial: label);
                  if (n != null && n.isNotEmpty && ctx.mounted) Navigator.pop(ctx, 'nota:$n');
                },
              ),
              ListTile(
                title: const Text('Dejar sin clasificar'),
                subtitle: const Text('Se conserva tal cual como pendiente'),
                onTap: () => Navigator.pop(ctx, ''),
              ),
              if (hasValue) _scopePicker(label, scope, (s) => setS(() => scope = s)),
            ]),
          ),
        ),
      ),
    );
    if (key == null) return;
    // Misma etiqueta en el mismo mensaje: misma respuesta (12.4.1).
    final norm = normalizeKey(label);
    for (final x in md!.items.where((x) => normalizeKey(x.label ?? x.raw) == norm && (x.amount != null) == hasValue)) {
      if (key.isEmpty) {
        x
          ..kind = DraftKind.nota
          ..concept = null
          ..doubt = Doubt.none
          ..why = 'Se guardará sin clasificar';
      } else {
        applyConcept(x, key);
        x.why = 'Elegido por el usuario';
      }
    }
    if (hasValue && key.isNotEmpty) await _remember(scope, 'concepto', label, key);
    _checkShift();
  }

  Future<void> _chooseScope(Draft d) async {
    final opts = d.scopeFamily == 'recogido'
        ? {'efectivo': 'Efectivo del turno', 'recogido_dia': 'Dinero recogido del día (acumulado)'}
        : {'dv_turno': 'Dinero de Venta del turno', 'dv_dia': 'Dinero de Venta del día (acumulado)'};
    final key = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text('«${d.label}» ${d.amount!.money()}: ¿del turno o del día?'),
        children: [
          for (final e in opts.entries)
            SimpleDialogOption(onPressed: () => Navigator.pop(ctx, e.key), child: Text(e.value)),
        ],
      ),
    );
    if (key == null) return;
    applyConcept(d, key);
    d.why = 'Alcance elegido por el usuario';
    _checkShift();
  }

  Future<void> _chooseCoverage(Draft r) async {
    final entries = md!.items.where((e) => e.kind == DraftKind.entrada && e.include && e.productId == r.productId).toList();
    final choice = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text('Reinversión de ${r.qty!.format()} ${_name(r.productId)}: ¿ya está en una entrada?'),
        children: [
          for (var i = 0; i < entries.length; i++)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, i),
              child: Text('Sí, en la entrada de ${entries[i].qty!.format()} (línea ${entries[i].line})'),
            ),
          SimpleDialogOption(onPressed: () => Navigator.pop(ctx, -1), child: const Text('No, es otra entrada')),
        ],
      ),
    );
    if (choice == null) return;
    r
      ..coveredBy = choice == -1 ? null : entries[choice]
      ..coverageDecided = true
      ..doubt = Doubt.none
      ..why = choice == -1 ? 'Entrada física aparte' : 'Incluida en la entrada de la línea ${entries[choice].line}';
    setState(() {});
  }

  Future<void> _chooseConflict(Draft d) async {
    final use = await confirm(context, 'Efectivo distinto', d.why ?? '', ok: 'Usar el importado');
    setState(() {
      d.doubt = Doubt.none;
      d.include = use;
      d.why = use ? 'Sustituye el efectivo registrado' : 'Se conserva el efectivo registrado';
    });
  }

  Future<void> _edit(Draft d) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(title: Text('Línea ${d.line}'), subtitle: Text(d.raw)),
          if (d.productText != null)
            ListTile(title: const Text('Cambiar producto'), onTap: () => Navigator.pop(ctx, 'product')),
          if (d.qty != null) ListTile(title: const Text('Cambiar cantidad'), onTap: () => Navigator.pop(ctx, 'qty')),
          if (d.amount != null) ListTile(title: const Text('Cambiar importe'), onTap: () => Navigator.pop(ctx, 'amount')),
          if (d.amount != null && d.kind != DraftKind.reinversion)
            ListTile(title: const Text('Cambiar qué es'), onTap: () => Navigator.pop(ctx, 'concept')),
        ]),
      ),
    );
    if (!mounted) return;
    switch (action) {
      case 'product':
        await _chooseProduct(d);
      case 'qty':
        final q = await askNumber(context, 'Cantidad', initial: d.qty);
        if (q != null) setState(() => d.qty = q);
      case 'amount':
        final a = await askNumber(context, 'Importe', initial: d.amount);
        if (a != null) setState(() => d.amount = a);
      case 'concept':
        await _chooseConcept(d);
    }
  }

  Future<void> _tap(Draft d) => switch (d.doubt) {
        Doubt.product => _chooseProduct(d),
        Doubt.label => _chooseConcept(d),
        Doubt.scope => _chooseScope(d),
        Doubt.coverage => _chooseCoverage(d),
        Doubt.conflict => _chooseConflict(d),
        _ => _edit(d),
      };

  // ---------- Vista previa y confirmación ----------

  void _preview() {
    final v = cv!, m = md!;
    final sv = v.shifts.firstWhere((s) => s.id == shiftId);
    final merged = previewShift(sv.shift, m);
    final cycle = Cycle(v.cycle.days, [for (final s in v.cycle.shifts) s == sv.shift ? merged : s],
        openingCount: v.cycle.openingCount, finalCount: v.cycle.finalCount);
    final issues = Reconciler.financial(cycle).where((i) => i.evidence.startsWith(merged.date.ddmmyyyy)).toList();
    final text = StringBuffer(v.reports.shiftReport(cycle, merged));
    if (issues.isNotEmpty) {
      text.write('\n\nINCIDENCIAS');
      for (final i in issues) {
        text.write('\n- ${i.problem}: ${i.evidence}');
      }
    }
    showReport(context, 'Vista previa (sin guardar)', text.toString());
  }

  Future<void> _confirm() async {
    if (importedBefore != null) {
      final again = await confirm(context, 'Mensaje ya importado',
          'Este mismo texto se importó el ${importedBefore!.day}/${importedBefore!.month}/${importedBefore!.year}. '
              '¿Importarlo otra vez?',
          ok: 'Importar igualmente');
      if (!again || !mounted) return;
    }
    final n = md!.items.where((d) => d.include).length;
    if (!await confirm(context, 'Confirmar importación', '$n datos se guardarán en el turno elegido.', ok: 'Importar')) {
      return;
    }
    if (!mounted) return;
    if (await guard(context, () => repo.importMessage(shiftId!, md!)) && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final m = md;
    final blocking = m?.blocking.length ?? 0;
    return Scaffold(
      appBar: AppBar(title: Text(m == null ? 'Importar mensaje de turno' : 'Revisar mensaje')),
      body: m == null ? _input() : _review(m),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: m == null
              ? FilledButton(onPressed: _interpret, child: const Text('Interpretar'))
              : Row(children: [
                  Expanded(
                    child: OutlinedButton(
                        onPressed: shiftId == null || blocking > 0 ? null : _preview, child: const Text('Vista previa')),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: shiftId == null || blocking > 0 ? null : _confirm,
                      child: Text(blocking > 0 ? '$blocking dudas' : 'Importar'),
                    ),
                  ),
                ]),
        ),
      ),
    );
  }

  Widget _input() => ListView(padding: const EdgeInsets.all(12), children: [
        const Text('Pega el mensaje tal como llegó (también sirve un chat exportado de WhatsApp). '
            'Nada se guarda hasta que confirmes.'),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.file_open_outlined),
          label: const Text('Abrir archivo (TXT o chat exportado)'),
          onPressed: () async {
            final t = await pickTextFile(context);
            if (t != null) setState(() => text.text = t);
          },
        ),
        const SizedBox(height: 8),
        TextField(
          controller: text,
          maxLines: 20,
          decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'Pega aquí el mensaje'),
        ),
      ]);

  String _summary(Draft d) {
    final money = d.amount?.money();
    return switch (d.kind) {
      DraftKind.entrada || DraftKind.baja =>
        '${d.qty!.format()} ${d.productId != null ? _name(d.productId) : '«${d.productText}»'}',
      DraftKind.reinversion =>
        '${d.qty!.format()} ${d.productId != null ? _name(d.productId) : '«${d.productText}»'} por $money',
      DraftKind.precio =>
        '${d.productId != null ? _name(d.productId) : '«${d.productText}»'}: ${d.oldPrice!.money()} → ${d.newPrice!.money()}'
            '${d.count != null ? ' (había ${d.count!.format()})' : ''}',
      DraftKind.gasto => '${d.label}: $money',
      DraftKind.efectivo => 'Efectivo del turno: $money',
      DraftKind.reportado => d.scope == null
          ? '«${d.label}»: $money'
          : '${d.reportedConcept == 'dineroVenta' ? 'Dinero de Venta' : 'Dinero recogido'} '
              '${d.scope == FigureScope.shift ? 'del turno' : 'del día'}: $money (solo para conciliar)',
      DraftKind.trabajador => 'Trabajador: ${d.text}',
      DraftKind.nota => d.concept != null
          ? '${d.concept}: ${d.text ?? money}'
          : '${d.label ?? d.raw}${d.text != null && d.text != d.label ? ': ${d.text}' : ''}',
    };
  }

  Widget _review(MessageDraft m) {
    final v = cv!;
    final received = m.received;
    return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
      Card(
        margin: const EdgeInsets.all(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(m.date != null || m.kind != null
                ? 'Detectado: ${m.date?.ddmmyyyy ?? 'sin fecha'} ${m.kind?.label ?? 'sin turno'}'
                : 'No se detectó fecha ni turno: elige el turno.'),
            if (m.sender != null || received != null)
              Text('Enviado${m.sender != null ? ' por ${m.sender}' : ''}'
                  '${received != null ? ' el ${received.day}/${received.month}/${received.year} '
                      '${received.hour.toString().padLeft(2, '0')}:${received.minute.toString().padLeft(2, '0')}' : ''}'),
            if (received != null &&
                m.date != null &&
                CommercialDate(received.year, received.month, received.day) != m.date)
              const Text('La fecha del texto manda sobre la de envío.', style: TextStyle(fontStyle: FontStyle.italic)),
            for (final w in m.warnings) Text(w, style: TextStyle(color: context.pal.gasto)),
            if (importedBefore != null)
              Text('Este mismo texto ya se importó.', style: TextStyle(color: context.pal.negative)),
            const SizedBox(height: 8),
            DropdownButtonFormField<int>(
              initialValue: shiftId,
              decoration: const InputDecoration(labelText: 'Turno destino'),
              items: [
                for (final s in v.shifts)
                  DropdownMenuItem(value: s.id, child: Text('${s.shift.date.ddmmyyyy} ${s.shift.kind.label}')),
              ],
              onChanged: v.row.closed
                  ? null
                  : (id) {
                      shiftId = id;
                      _checkShift();
                    },
            ),
            if (m.date != null && !v.cycle.days.contains(m.date))
              Text('La fecha ${m.date!.ddmmyyyy} no pertenece a este ciclo.', style: TextStyle(color: context.pal.negative)),
          ]),
        ),
      ),
      for (final d in m.items)
        CheckboxListTile(
          value: d.include,
          onChanged: (b) => setState(() {
            d.include = b!;
            refreshCoverage(m);
          }),
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(unbroken('${_kindLabel[d.kind]} · ${_summary(d)}')),
          subtitle: Text(
            [if (d.why != null) d.why!, 'Línea ${d.line}: ${d.raw}'].join('\n'),
            style: TextStyle(
                color: d.blocking
                    ? context.pal.negative
                    : d.doubt == Doubt.label || d.doubt == Doubt.duplicate
                        ? context.pal.gasto
                        : null),
          ),
          secondary: IconButton(
            icon: Icon(d.blocking ? Icons.help_outline : Icons.edit_outlined),
            tooltip: d.blocking ? 'Resolver' : 'Editar',
            onPressed: () => _tap(d),
          ),
        ),
    ]);
  }
}
