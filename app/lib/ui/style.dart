import 'dart:math' as math;

import 'package:control_core/control_core.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'icons.dart';

/// Identidad visual (D-15): Carbón por defecto. El tema, el color de acento y
/// el tamaño de letra se eligen en Apariencia.

/// Cómo se pinta un producto en Ventas.
enum Finish { plain, priceTag, solid }

/// Un tema completo. El color solo lleva significado: el acento marca lo que
/// está elegido; los demás, el tipo de movimiento y si sobra o falta.
class Palette extends ThemeExtension<Palette> {
  final String id, name;
  final bool dark;
  final Finish finish;
  final double tint; // tarjetas de movimiento: 0 = solo borde, 1 = macizas
  final Color bg, card, tile, line, ink, muted, accent;
  final Color entrada, baja, gasto, reinversion, precio;
  const Palette(this.id, this.name,
      {this.dark = true,
      this.finish = Finish.plain,
      this.tint = 0.14,
      required this.bg,
      required this.card,
      required this.tile,
      required this.line,
      required this.ink,
      required this.muted,
      required this.accent,
      required this.entrada,
      required this.baja,
      required this.gasto,
      required this.reinversion,
      required this.precio});

  Color get positive => entrada;
  Color get negative => baja;

  Color ofType(String type) => switch (type) {
        'entrada' => entrada,
        'baja' => baja,
        'gasto' => gasto,
        'reinversion' => reinversion,
        'precio' => precio,
        _ => muted,
      };

  Color ofProduct(String name) {
    final c = productLook(name).$2.color;
    return dark ? c : Color.lerp(c, Colors.black, 0.45)!;
  }

  @override
  Palette copyWith() => this;
  @override
  Palette lerp(Palette? other, double t) => other ?? this;
}

const skins = <Palette>[
  Palette('carbon', 'Carbón',
      tint: 0,
      bg: Color(0xFF0F0F0F),
      card: Color(0xFF1B1B1B),
      tile: Color(0xFF272727),
      line: Color(0xFF363636),
      ink: Color(0xFFF6F6F6),
      muted: Color(0xFFA8A8A8),
      accent: Colors.white,
      entrada: Color(0xFF3FE08F),
      baja: Color(0xFFFF5F52),
      gasto: Color(0xFFFFC21F),
      reinversion: Color(0xFFA97FFF),
      precio: Color(0xFFFF93C9)),
  Palette('recibo', 'Recibo',
      finish: Finish.priceTag,
      bg: Color(0xFF151311),
      card: Color(0xFF211E1B),
      tile: Color(0xFF2D2925),
      line: Color(0xFF3D3731),
      ink: Color(0xFFF7F2E9),
      muted: Color(0xFFB3A99B),
      accent: Color(0xFFFFB31A),
      entrada: Color(0xFF5FD6A0),
      baja: Color(0xFFFF7358),
      gasto: Color(0xFFFFC44D),
      reinversion: Color(0xFFBE8CFF),
      precio: Color(0xFFFF9CC8)),
  Palette('bloques', 'Bloques',
      finish: Finish.solid,
      tint: 1,
      bg: Colors.black,
      card: Color(0xFF151515),
      tile: Color(0xFF202020),
      line: Color(0xFF2E2E2E),
      ink: Colors.white,
      muted: Color(0xFFA3A3A3),
      accent: Color(0xFFD3FF3B),
      entrada: Color(0xFF22E39A),
      baja: Color(0xFFFF6352),
      gasto: Color(0xFFFFC52E),
      reinversion: Color(0xFFA584FF),
      precio: Color(0xFFFFA0C8)),
  Palette('cafe', 'Café',
      bg: Color(0xFF17100B),
      card: Color(0xFF251A12),
      tile: Color(0xFF332519),
      line: Color(0xFF473526),
      ink: Color(0xFFFCF3E7),
      muted: Color(0xFFC4AD94),
      accent: Color(0xFFFF9838),
      entrada: Color(0xFFA3D65C),
      baja: Color(0xFFFF7565),
      gasto: Color(0xFFFFD062),
      reinversion: Color(0xFFD79AFF),
      precio: Color(0xFF62D3C6)),
  Palette('dia', 'Día',
      dark: false,
      tint: 0,
      bg: Color(0xFFF1F1EF),
      card: Colors.white,
      tile: Color(0xFFF0F0EE),
      line: Color(0xFFD9D9D5),
      ink: Color(0xFF161616),
      muted: Color(0xFF5F5F5F),
      accent: Color(0xFF161616),
      entrada: Color(0xFF0A7A45),
      baja: Color(0xFFC62B20),
      gasto: Color(0xFF8A5A00),
      reinversion: Color(0xFF6538CF),
      precio: Color(0xFFB02C78)),
  Palette('papel', 'Papel',
      dark: false,
      bg: Color(0xFFEDE4D3),
      card: Color(0xFFFBF6EA),
      tile: Color(0xFFF2EAD9),
      line: Color(0xFFD8CCB5),
      ink: Color(0xFF1E1A15),
      muted: Color(0xFF665C4E),
      accent: Color(0xFFA8480A),
      entrada: Color(0xFF2B7337),
      baja: Color(0xFFB93320),
      gasto: Color(0xFF835500),
      reinversion: Color(0xFF7139B8),
      precio: Color(0xFF0B6E66)),
];

/// Color de acento; null = el del tema.
const accents = <(String, Color?)>[
  ('Del tema', null),
  ('Blanco', Colors.white),
  ('Ámbar', Color(0xFFFFB31A)),
  ('Naranja', Color(0xFFFF9838)),
  ('Lima', Color(0xFFD3FF3B)),
  ('Esmeralda', Color(0xFF3FE08F)),
  ('Turquesa', Color(0xFF3FD9C8)),
  ('Rosa', Color(0xFFFF93C9)),
  ('Rojo', Color(0xFFFF6A5E)),
  ('Violeta', Color(0xFFB491FF)),
  ('Celeste', Color(0xFF6CCBFF)),
];

const scales = <(String, double)>[('Pequeña', 0.9), ('Normal', 1.0), ('Grande', 1.15)];

class Look {
  final int skin, accent, scale;
  const Look({this.skin = 0, this.accent = 0, this.scale = 1});

  double get textScale => scales[scale].$2;

  String encode() => '${skins[skin].id},$accent,$scale';

  /// Lo guardado antes de D-15 (fondo y acento) vuelve al tema por defecto y
  /// conserva el tamaño de letra.
  static Look decode(String? s) {
    final p = (s ?? '').split(',');
    if (p.length != 3) return const Look();
    final skin = skins.indexWhere((k) => k.id == p[0]);
    return Look(
      skin: skin < 0 ? 0 : skin,
      accent: skin < 0 ? 0 : (int.tryParse(p[1]) ?? 0).clamp(0, accents.length - 1),
      scale: (int.tryParse(p[2]) ?? 1).clamp(0, scales.length - 1),
    );
  }

  Look copyWith({int? skin, int? accent, int? scale}) =>
      Look(skin: skin ?? this.skin, accent: accent ?? this.accent, scale: scale ?? this.scale);
}

/// Apariencia actual; la app se redibuja al cambiarla.
final look = ValueNotifier<Look>(const Look());

/// Texto legible sobre un color macizo.
Color inkOn(Color c) => c.computeLuminance() > 0.3 ? const Color(0xFF111111) : Colors.white;

ThemeData buildTheme(Look l) {
  final k = skins[l.skin], picked = accents[l.accent].$2;
  // Sobre fondo claro, el acento elegido se oscurece para que se lea.
  final accent = picked == null ? k.accent : (k.dark ? picked : Color.lerp(picked, Colors.black, 0.55)!);
  final on = inkOn(accent);
  final scheme = (k.dark ? const ColorScheme.dark() : const ColorScheme.light()).copyWith(
    primary: accent,
    onPrimary: on,
    secondary: accent,
    onSecondary: on,
    secondaryContainer: accent,
    onSecondaryContainer: on,
    primaryContainer: accent,
    onPrimaryContainer: on,
    tertiary: accent,
    onTertiary: on,
    tertiaryContainer: k.tile,
    onTertiaryContainer: k.ink,
    surface: k.card,
    onSurface: k.ink,
    onSurfaceVariant: k.muted,
    surfaceContainerHighest: k.tile,
    surfaceContainerHigh: k.card,
    surfaceContainer: k.card,
    surfaceContainerLow: k.card,
    outline: k.line,
    outlineVariant: k.line,
    error: k.baja,
    inverseSurface: k.ink,
    onInverseSurface: k.bg,
    inversePrimary: k.bg,
  );
  RoundedRectangleBorder round(double r, [Color? side]) =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(r), side: side == null ? BorderSide.none : BorderSide(color: side));
  final field = OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: k.line));
  const buttonText = TextStyle(fontFamily: 'Barlow', fontSize: 15.5, fontWeight: FontWeight.w700);
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Barlow',
    // Barlow es más estrecha que Roboto: un punto más para leer igual.
    textTheme: const TextTheme(
      bodyLarge: TextStyle(fontSize: 16.5),
      bodyMedium: TextStyle(fontSize: 15),
      bodySmall: TextStyle(fontSize: 13.5),
    ),
    brightness: scheme.brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: k.bg,
    canvasColor: k.bg,
    extensions: [k],
    appBarTheme: AppBarTheme(
      backgroundColor: k.bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(fontFamily: 'Barlow', fontSize: 21, fontWeight: FontWeight.w700, color: k.ink),
    ),
    cardTheme: CardThemeData(
      color: k.card,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      margin: const EdgeInsets.fromLTRB(12, 5, 12, 5),
      shape: round(18),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 62,
      backgroundColor: k.card,
      indicatorColor: accent,
      surfaceTintColor: Colors.transparent,
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(size: 23, color: s.contains(WidgetState.selected) ? on : k.muted)),
      labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(
          fontFamily: 'Barlow',
          fontSize: 12.5,
          fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
          color: s.contains(WidgetState.selected) ? k.ink : k.muted)),
    ),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(textStyle: buttonText, shape: round(12))),
    outlinedButtonTheme:
        OutlinedButtonThemeData(style: OutlinedButton.styleFrom(foregroundColor: k.ink, textStyle: buttonText, side: BorderSide(color: k.muted), shape: round(12))),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: k.ink, textStyle: buttonText, shape: round(12))),
    segmentedButtonTheme: SegmentedButtonThemeData(style: SegmentedButton.styleFrom(textStyle: buttonText, side: BorderSide(color: k.line), shape: round(12))),
    bottomSheetTheme: BottomSheetThemeData(backgroundColor: k.card, surfaceTintColor: Colors.transparent),
    dialogTheme: DialogThemeData(
      backgroundColor: k.card,
      surfaceTintColor: Colors.transparent,
      shape: round(20),
      titleTextStyle: TextStyle(fontFamily: 'Barlow', fontSize: 20, fontWeight: FontWeight.w700, color: k.ink),
    ),
    popupMenuTheme: PopupMenuThemeData(color: k.tile, surfaceTintColor: Colors.transparent, shape: round(14)),
    drawerTheme: DrawerThemeData(backgroundColor: k.bg),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: k.ink,
      contentTextStyle: TextStyle(fontFamily: 'Barlow', fontSize: 15, fontWeight: FontWeight.w600, color: k.bg),
      behavior: SnackBarBehavior.floating,
      shape: round(12),
    ),
    inputDecorationTheme: InputDecorationTheme(
      isDense: true,
      filled: true,
      fillColor: k.tile,
      hintStyle: TextStyle(color: k.muted),
      border: field,
      enabledBorder: field,
      focusedBorder: field.copyWith(borderSide: BorderSide(color: accent, width: 2)),
    ),
    dividerTheme: DividerThemeData(color: k.line, space: 1),
  );
}

extension Pal on BuildContext {
  Palette get pal => Theme.of(this).extension<Palette>() ?? skins.first;
  Color get accentColor => Theme.of(this).colorScheme.primary;
  Color get onAccent => Theme.of(this).colorScheme.onPrimary;
}

const tabular = [FontFeature.tabularFigures()];

/// Texto con cifras alineadas.
TextStyle ts(double size, [FontWeight weight = FontWeight.w500, Color? color]) =>
    TextStyle(fontSize: size, fontWeight: weight, color: color, height: 1.2, fontFeatures: tabular);

/// Tarjeta con título, acción opcional y contenido.
class Panel extends StatelessWidget {
  final String title;
  final Widget? action;
  final List<Widget> children;
  final EdgeInsets padding;
  const Panel(this.title,
      {super.key, this.action, required this.children, this.padding = const EdgeInsets.fromLTRB(16, 4, 16, 14)});

  @override
  Widget build(BuildContext context) => Card(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
            child: Row(children: [
              Expanded(child: Text(title, style: ts(17, FontWeight.w700))),
              ?action,
            ]),
          ),
          Padding(padding: padding, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children)),
        ]),
      );
}

/// Cifra con etiqueta.
class Figure extends StatelessWidget {
  final String label, value;
  final Color? color;
  final bool big;
  final VoidCallback? onTap;
  final IconData icon; // qué hace el toque: por defecto, editar
  const Figure(this.label, this.value, {super.key, this.color, this.big = false, this.onTap, this.icon = Ic.pencil});

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(child: Text(label, style: ts(13.5, FontWeight.w500, context.pal.muted))),
              if (onTap != null)
                Padding(padding: const EdgeInsets.only(left: 4), child: Icon(icon, size: 13, color: context.pal.muted)),
            ]),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(value, style: ts(big ? 28 : 20, big ? FontWeight.w800 : FontWeight.w700, color)),
            ),
          ]),
        ),
      );
}

/// Fila etiqueta–valor alineada.
class KV extends StatelessWidget {
  final String label, value;
  final bool strong;
  final Color? color;
  final VoidCallback? onTap;
  const KV(this.label, this.value, {super.key, this.strong = false, this.color, this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Text(label, style: TextStyle(fontWeight: strong ? FontWeight.w700 : null))),
            const SizedBox(width: 12),
            Flexible(
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(value,
                    textAlign: TextAlign.right,
                    style: TextStyle(fontWeight: strong ? FontWeight.w800 : FontWeight.w600, color: color, fontFeatures: tabular)),
              ),
            ),
          ]),
        ),
      );
}

/// Los miles de un importe no se parten entre dos líneas.
String unbroken(String s) => s.replaceAll(RegExp(r'(?<=\d) (?=\d{3}(\D|$))'), '\u00A0');

/// «Sobra $650» en verde, «Falta $300» en rojo, «Cuadra» en gris.
(String, Color) diffLabel(BuildContext context, Dec d) => d.isZero
    ? ('Cuadra', context.pal.muted)
    : d.isNegative
        ? ('Falta ${(-d).money()}', context.pal.negative)
        : ('Sobra ${d.money()}', context.pal.positive);

/// Cantidad legible: el Criollo en cajas y sueltos («0,15 · 3 sueltos»).
String qtyLabel(Dec q, Dec unit) {
  if (unit == Dec.int(1) || unit.isZero) return q.format();
  final n = q.div(unit, 2);
  return n.isInteger ? '${q.format()} · ${n.format().split(',').first} sueltos' : q.format();
}

Future<void> copyText(BuildContext context, String text, {String done = 'Texto copiado'}) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(done)));
}

class ProductAvatar extends StatelessWidget {
  final String name;
  final double size;
  const ProductAvatar(this.name, {super.key, this.size = 32});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: context.pal.tile, borderRadius: BorderRadius.circular(size * 0.3)),
        child: Icon(productLook(name).$1, color: context.pal.ofProduct(name), size: size * 0.6),
      );
}

// ---------- Gráficos ----------

/// Medidor semicircular de cuadre: el centro es «cuadra»; a la derecha sobra
/// (verde) y a la izquierda falta (rojo), relativo a [scale].
class Gauge extends StatelessWidget {
  final Dec diff, scale;
  const Gauge(this.diff, this.scale, {super.key});

  @override
  Widget build(BuildContext context) {
    final (label, color) = diffLabel(context, diff);
    final s = scale.isZero ? 1.0 : double.parse(scale.toCanonical()).abs();
    final ratio = double.parse(diff.toCanonical()) / s, r = ratio.clamp(-1.0, 1.0);
    return SizedBox(
      height: 130,
      child: Stack(alignment: Alignment.bottomCenter, children: [
        Positioned.fill(child: CustomPaint(painter: _GaugePainter(r, color, context.pal.line))),
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(label, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color, fontFeatures: tabular)),
            Text('${(ratio * 100).abs().toStringAsFixed(1).replaceAll('.', ',')} % del Dinero de Venta',
                style: ts(13.5, FontWeight.w500, context.pal.muted)),
          ]),
        ),
      ]),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double r;
  final Color color, track;
  _GaugePainter(this.r, this.color, this.track);

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min(size.width / 2, size.height) - 10;
    final c = Offset(size.width / 2, size.height - 6);
    final rect = Rect.fromCircle(center: c, radius: radius);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, math.pi, math.pi, false, p..color = track);
    // Desde el centro (arriba) hacia la derecha (sobra) o la izquierda (falta).
    canvas.drawArc(rect, -math.pi / 2, r * math.pi / 2 * 1.0, false, p..color = color);
  }

  @override
  bool shouldRepaint(_GaugePainter o) => o.r != r || o.color != color;
}

/// Barras horizontales por producto: etiqueta, valor y barra proporcional.
class HBars extends StatelessWidget {
  final List<(String, String, String, double)> rows; // producto, etiqueta, valor, peso
  const HBars(this.rows, {super.key});

  @override
  Widget build(BuildContext context) {
    final max = rows.fold<double>(0, (a, r) => math.max(a, r.$4));
    return Column(children: [
      for (final (product, label, value, w) in rows)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(children: [
            ProductAvatar(product),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis)),
                  Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontFeatures: tabular)),
                ]),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: max == 0 ? 0 : w / max,
                    minHeight: 6,
                    backgroundColor: context.pal.line,
                    color: context.pal.ofProduct(product),
                  ),
                ),
              ]),
            ),
          ]),
        ),
    ]);
  }
}

/// Barras verticales apiladas: mañana abajo, noche arriba, una por día.
class DayBars extends StatelessWidget {
  final List<(String, double, double)> days; // etiqueta, mañana, noche
  const DayBars(this.days, {super.key});

  @override
  Widget build(BuildContext context) {
    final max = days.fold<double>(0, (a, d) => math.max(a, d.$2 + d.$3));
    final night = context.accentColor, morning = Color.lerp(night, context.pal.card, 0.55)!;
    String k(double v) => v >= 1000 ? '\$${(v / 1000).toStringAsFixed(1).replaceAll('.', ',')} mil' : '\$${v.toStringAsFixed(0)}';
    return Column(children: [
      SizedBox(
        height: 160,
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          for (final (label, m, n) in days)
            Expanded(
              child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                Text(k(m + n), style: ts(14, FontWeight.w700)),
                const SizedBox(height: 4),
                Container(
                  width: 34,
                  height: max == 0 ? 0 : 100 * n / max,
                  decoration: BoxDecoration(color: night, borderRadius: const BorderRadius.vertical(top: Radius.circular(6))),
                ),
                Container(width: 34, height: max == 0 ? 0 : 100 * m / max, color: morning),
                const SizedBox(height: 6),
                Text(label, style: ts(13.5, FontWeight.w500, context.pal.muted)),
              ]),
            ),
        ]),
      ),
      const SizedBox(height: 8),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        _legend(morning, 'Mañana', context),
        const SizedBox(width: 16),
        _legend(night, 'Noche', context),
      ]),
    ]);
  }

  Widget _legend(Color c, String t, BuildContext context) => Row(children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 6),
        Text(t, style: ts(13.5, FontWeight.w500, context.pal.muted)),
      ]);
}

double toDouble(Dec d) => double.parse(d.toCanonical());

/// Informe de texto mostrado como tarjetas. El texto se copia tal cual.
/// Las líneas en MAYÚSCULAS son secciones; «etiqueta: valor» se alinea.
class ReportView extends StatelessWidget {
  final String text;
  const ReportView(this.text, {super.key});

  static bool _isHeader(String l) => l.trim().isNotEmpty && l == l.toUpperCase() && RegExp(r'[A-ZÁÉÍÓÚÑ]{3}').hasMatch(l);

  static String _title(String h) => h[0] + h.substring(1).toLowerCase();

  @override
  Widget build(BuildContext context) {
    final sections = <(String, List<String>)>[];
    var title = '';
    final head = <String>[];
    for (final l in text.split('\n')) {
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
            child: Text(l, style: TextStyle(fontWeight: FontWeight.w700, color: context.accentColor)));
      }
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Text(item, style: TextStyle(fontWeight: total ? FontWeight.w800 : null, fontFeatures: tabular)),
      );
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (title.isNotEmpty || head.isNotEmpty)
        Panel(title.isEmpty ? 'Informe' : _title(title), children: [for (final l in head) line(l)]),
      for (final (h, ls) in sections)
        Panel(_title(h),
            children: ls.isEmpty ? [Text('—', style: TextStyle(color: context.pal.muted))] : [for (final l in ls) line(l)]),
    ]);
  }
}
