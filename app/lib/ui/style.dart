import 'package:control_core/control_core.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Identidad visual (D-11): clara y sobria, tarjetas blancas, cifras grandes
/// y un solo color de acento.
const accent = Color(0xFF2D4A7A);
const positive = Color(0xFF1E7B4F);
const negative = Color(0xFFB3261E);
const muted = Color(0xFF6B7280);
const _canvas = Color(0xFFF4F5F7);
const _line = Color(0xFFE2E5EA);

ThemeData appTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: accent, surface: Colors.white).copyWith(primary: accent);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: _canvas,
    appBarTheme: const AppBarTheme(
      backgroundColor: _canvas,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: _line)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: accent.withValues(alpha: 0.12),
      surfaceTintColor: Colors.transparent,
    ),
    inputDecorationTheme: const InputDecorationTheme(isDense: true),
    dividerTheme: const DividerThemeData(color: _line, space: 1),
  );
}

const tabular = [FontFeature.tabularFigures()];

/// Tarjeta con título, acción opcional y contenido.
class Panel extends StatelessWidget {
  final String title;
  final Widget? action;
  final List<Widget> children;
  final EdgeInsets padding;
  const Panel(this.title, {super.key, this.action, required this.children, this.padding = const EdgeInsets.fromLTRB(16, 4, 16, 14)});

  @override
  Widget build(BuildContext context) => Card(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
            child: Row(children: [
              Expanded(
                child: Text(title.toUpperCase(),
                    style: const TextStyle(fontSize: 12, letterSpacing: 0.8, fontWeight: FontWeight.w600, color: muted)),
              ),
              ?action,
            ]),
          ),
          Padding(padding: padding, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children)),
        ]),
      );
}

/// Cifra con etiqueta: «Efectivo / $35 540».
class Figure extends StatelessWidget {
  final String label, value;
  final Color? color;
  final bool big;
  final VoidCallback? onTap;
  const Figure(this.label, this.value, {super.key, this.color, this.big = false, this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(child: Text(label, style: const TextStyle(fontSize: 12, color: muted))),
              if (onTap != null) const Padding(padding: EdgeInsets.only(left: 4), child: Icon(Icons.edit, size: 12, color: muted)),
            ]),
            const SizedBox(height: 2),
            Text(value,
                style: TextStyle(
                    fontSize: big ? 24 : 17, fontWeight: FontWeight.w700, color: color, fontFeatures: tabular)),
          ]),
        ),
      );
}

/// Fila etiqueta–valor alineada.
class KV extends StatelessWidget {
  final String label, value;
  final bool strong;
  final Color? color;
  const KV(this.label, this.value, {super.key, this.strong = false, this.color});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Text(label, style: TextStyle(fontWeight: strong ? FontWeight.w600 : null))),
          const SizedBox(width: 12),
          Text(value,
              style: TextStyle(
                  fontWeight: strong ? FontWeight.w700 : FontWeight.w500, color: color, fontFeatures: tabular)),
        ]),
      );
}

/// «Sobra $650» en verde, «Falta $300» en rojo, «Cuadra» en gris.
(String, Color) diffLabel(Dec d) => d.isZero
    ? ('Cuadra', muted)
    : d.isNegative
        ? ('Falta ${(-d).money()}', negative)
        : ('Sobra ${d.money()}', positive);

/// Cantidad legible: el Criollo en cajas y cigarros («0,15 · 3 cigarros»).
String qtyLabel(Dec q, Dec unit) {
  if (unit == Dec.int(1) || unit.isZero) return q.format();
  final n = q.div(unit, 2);
  return n.isInteger ? '${q.format()} · ${n.format().split(',').first} sueltos' : q.format();
}

/// Informe de texto mostrado como tarjetas. El texto se copia tal cual.
/// Las líneas en MAYÚSCULAS son secciones; «etiqueta: valor» se alinea.
class ReportView extends StatelessWidget {
  final String text;
  const ReportView(this.text, {super.key});

  static bool _isHeader(String l) => l.trim().isNotEmpty && l == l.toUpperCase() && RegExp(r'[A-ZÁÉÍÓÚÑ]{3}').hasMatch(l);

  @override
  Widget build(BuildContext context) {
    final lines = text.split('\n');
    final sections = <(String, List<String>)>[];
    var title = '';
    final head = <String>[];
    for (final l in lines) {
      if (_isHeader(l)) {
        if (sections.isEmpty && title.isEmpty && head.isEmpty) {
          title = l;
          continue;
        }
        sections.add((l, []));
      } else if (sections.isEmpty) {
        head.add(l);
      } else {
        sections.last.$2.add(l);
      }
    }
    Widget line(String l) {
      final total = l.startsWith('TOTAL');
      final item = l.startsWith('- ') ? l.substring(2) : l;
      final m = RegExp(r'^(.*?):\s+(.+)$').firstMatch(item);
      if (m != null && m.group(2)!.contains(r'$') && !m.group(2)!.contains(';')) {
        return KV(m.group(1)!, m.group(2)!, strong: total);
      }
      if (RegExp(r'^Día \d').hasMatch(l)) {
        return Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 2),
            child: Text(l, style: const TextStyle(fontWeight: FontWeight.w600, color: accent)));
      }
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Text(item, style: TextStyle(fontWeight: total ? FontWeight.w700 : null, fontFeatures: tabular)),
      );
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (title.isNotEmpty || head.isNotEmpty)
        Panel(title.isEmpty ? 'Informe' : title, children: [for (final l in head) line(l)]),
      for (final (h, ls) in sections)
        Panel(h, children: ls.isEmpty ? [const Text('—', style: TextStyle(color: muted))] : [for (final l in ls) line(l)]),
    ]);
  }
}

Future<void> copyText(BuildContext context, String text, {String done = 'Texto copiado'}) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(done)));
}
