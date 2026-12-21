import 'dart:math' as math;

import 'package:control_core/control_core.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Identidad visual (D-12): oscura por defecto, con fondos, acentos, tamaño
/// de letra y temas con nombre elegibles en Apariencia.

enum Base { oscuro, negro, claro }

const baseLabels = {Base.oscuro: 'Oscuro', Base.negro: 'Negro', Base.claro: 'Claro'};

const accents = <(String, Color)>[
  ('Azul', Color(0xFF5B8CFF)),
  ('Cian', Color(0xFF22D3EE)),
  ('Esmeralda', Color(0xFF34D399)),
  ('Violeta', Color(0xFFA78BFA)),
  ('Ámbar', Color(0xFFFBBF24)),
  ('Rosa', Color(0xFFF472B6)),
  ('Naranja', Color(0xFFFB923C)),
  ('Lima', Color(0xFFA3E635)),
  ('Rojo', Color(0xFFF87171)),
  ('Turquesa', Color(0xFF2DD4BF)),
];

const scales = <(String, double)>[('Pequeña', 0.9), ('Normal', 1.0), ('Grande', 1.15)];

class Look {
  final Base base;
  final int accent;
  final int scale;
  const Look({this.base = Base.oscuro, this.accent = 0, this.scale = 1});

  Color get color => accents[accent].$2;
  double get textScale => scales[scale].$2;

  String encode() => '${base.name},$accent,$scale';
  static Look decode(String? s) {
    final p = (s ?? '').split(',');
    if (p.length != 3) return const Look();
    return Look(
      base: Base.values.firstWhere((b) => b.name == p[0], orElse: () => Base.oscuro),
      accent: (int.tryParse(p[1]) ?? 0).clamp(0, accents.length - 1),
      scale: (int.tryParse(p[2]) ?? 1).clamp(0, scales.length - 1),
    );
  }

  Look copyWith({Base? base, int? accent, int? scale}) =>
      Look(base: base ?? this.base, accent: accent ?? this.accent, scale: scale ?? this.scale);
}

/// Temas completos con nombre.
const presets = <(String, Look)>[
  ('Noche', Look()),
  ('Océano', Look(accent: 1)),
  ('Esmeralda', Look(base: Base.negro, accent: 2)),
  ('Lavanda', Look(base: Base.negro, accent: 3)),
  ('Atardecer', Look(accent: 6)),
  ('Día', Look(base: Base.claro)),
  ('Papel', Look(base: Base.claro, accent: 4)),
];

/// Apariencia actual; la app se redibuja al cambiarla.
final look = ValueNotifier<Look>(const Look());

/// Colores con significado, según el fondo.
class Palette extends ThemeExtension<Palette> {
  final Color positive, negative, muted, line, tile, entrada, baja, gasto, reinversion, precio;
  const Palette(
      {required this.positive,
      required this.negative,
      required this.muted,
      required this.line,
      required this.tile,
      required this.entrada,
      required this.baja,
      required this.gasto,
      required this.reinversion,
      required this.precio});

  @override
  Palette copyWith() => this;
  @override
  Palette lerp(Palette? other, double t) => other ?? this;
}

ThemeData buildTheme(Look l) {
  final dark = l.base != Base.claro;
  final bg = switch (l.base) { Base.oscuro => const Color(0xFF111318), Base.negro => Colors.black, Base.claro => const Color(0xFFF3F4F7) };
  final card = switch (l.base) { Base.oscuro => const Color(0xFF1B1E26), Base.negro => const Color(0xFF121212), Base.claro => Colors.white };
  final line = dark ? const Color(0xFF2A2F3A) : const Color(0xFFE2E5EA);
  final scheme = ColorScheme.fromSeed(seedColor: l.color, brightness: dark ? Brightness.dark : Brightness.light)
      .copyWith(primary: l.color, onPrimary: dark ? Colors.black : Colors.white, surface: card);
  final pal = Palette(
    positive: dark ? const Color(0xFF3DDC97) : const Color(0xFF15803D),
    negative: dark ? const Color(0xFFFF6B6B) : const Color(0xFFDC2626),
    muted: dark ? const Color(0xFF8B93A5) : const Color(0xFF6B7280),
    line: line,
    tile: dark ? Color.alphaBlend(Colors.white.withValues(alpha: 0.04), card) : const Color(0xFFF7F8FA),
    entrada: dark ? const Color(0xFF34D399) : const Color(0xFF059669),
    baja: dark ? const Color(0xFFF87171) : const Color(0xFFDC2626),
    gasto: dark ? const Color(0xFFFBBF24) : const Color(0xFFD97706),
    reinversion: dark ? const Color(0xFFA78BFA) : const Color(0xFF7C3AED),
    precio: dark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7),
  );
  return ThemeData(
    useMaterial3: true,
    brightness: dark ? Brightness.dark : Brightness.light,
    colorScheme: scheme,
    scaffoldBackgroundColor: bg,
    canvasColor: bg,
    extensions: [pal],
    appBarTheme: AppBarTheme(backgroundColor: bg, surfaceTintColor: Colors.transparent, elevation: 0, centerTitle: false),
    cardTheme: CardThemeData(
      color: card,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: line)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: card,
      indicatorColor: l.color.withValues(alpha: 0.18),
      surfaceTintColor: Colors.transparent,
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(color: s.contains(WidgetState.selected) ? l.color : pal.muted)),
    ),
    bottomSheetTheme: BottomSheetThemeData(backgroundColor: card, surfaceTintColor: Colors.transparent),
    dialogTheme: DialogThemeData(backgroundColor: card, surfaceTintColor: Colors.transparent),
    drawerTheme: DrawerThemeData(backgroundColor: bg),
    inputDecorationTheme: InputDecorationTheme(
      isDense: true,
      filled: true,
      fillColor: pal.tile,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: line)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: line)),
    ),
    dividerTheme: DividerThemeData(color: line, space: 1),
  );
}

final _fallback = buildTheme(const Look()).extension<Palette>()!;

extension Pal on BuildContext {
  Palette get pal => Theme.of(this).extension<Palette>() ?? _fallback;
  Color get accentColor => Theme.of(this).colorScheme.primary;
}

const tabular = [FontFeature.tabularFigures()];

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
              Expanded(child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700))),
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
  const Figure(this.label, this.value, {super.key, this.color, this.big = false, this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(child: Text(label, style: TextStyle(fontSize: 12, color: context.pal.muted))),
              if (onTap != null)
                Padding(padding: const EdgeInsets.only(left: 4), child: Icon(Icons.edit, size: 12, color: context.pal.muted)),
            ]),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(value,
                  style: TextStyle(fontSize: big ? 26 : 17, fontWeight: FontWeight.w800, color: color, fontFeatures: tabular)),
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

// ---------- Productos: icono y color ----------

const _iconWords = <(String, IconData)>[
  ('pizza', Icons.local_pizza),
  ('yogurt', Icons.icecream),
  ('helado', Icons.icecream),
  ('sorbeto', Icons.icecream),
  ('cigarro', Icons.smoking_rooms),
  ('galleta', Icons.cookie),
  ('pellys', Icons.cookie),
  ('refresco', Icons.local_drink),
  ('cups', Icons.local_drink),
  ('nayara', Icons.local_drink),
  ('jugo', Icons.emoji_food_beverage),
  ('nectar', Icons.emoji_food_beverage),
  ('agua', Icons.water_drop),
  ('cerveza', Icons.sports_bar),
  ('malta', Icons.sports_bar),
  ('ron', Icons.liquor),
  ('whisky', Icons.liquor),
  ('energizante', Icons.bolt),
  ('huevo', Icons.egg),
  ('pastel', Icons.cake),
  ('bizcocho', Icons.cake),
  ('ponque', Icons.cake),
  ('parranda', Icons.cake),
  ('paniqu', Icons.bakery_dining),
  ('mantecado', Icons.bakery_dining),
  ('jabita', Icons.shopping_bag),
  ('fosforera', Icons.local_fire_department),
  ('moneda', Icons.toll),
  ('crema', Icons.coffee),
  ('nutela', Icons.breakfast_dining),
];

IconData? productIcon(String name) {
  final k = normalizeKey(name);
  for (final (w, i) in _iconWords) {
    if (k.contains(w)) return i;
  }
  return null;
}

const _tileColors = [
  Color(0xFF5B8CFF), Color(0xFF22D3EE), Color(0xFF34D399), Color(0xFFA78BFA), Color(0xFFFBBF24),
  Color(0xFFF472B6), Color(0xFFFB923C), Color(0xFFA3E635), Color(0xFFF87171), Color(0xFF2DD4BF),
];

/// Color estable por producto (por su nombre).
Color productColor(String name) => _tileColors[normalizeKey(name).codeUnits.fold(7, (a, b) => (a * 31 + b) & 0x7fffffff) % _tileColors.length];

class ProductAvatar extends StatelessWidget {
  final String name;
  final double size;
  const ProductAvatar(this.name, {super.key, this.size = 32});

  @override
  Widget build(BuildContext context) {
    final c = productColor(name), icon = productIcon(name);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: c.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(size * 0.32)),
      child: icon != null
          ? Icon(icon, color: c, size: size * 0.58)
          : Text(name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase(),
              style: TextStyle(color: c, fontWeight: FontWeight.w800, fontSize: size * 0.48)),
    );
  }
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
    final r = (double.parse(diff.toCanonical()) / s).clamp(-1.0, 1.0);
    return SizedBox(
      height: 130,
      child: Stack(alignment: Alignment.bottomCenter, children: [
        Positioned.fill(child: CustomPaint(painter: _GaugePainter(r, color, context.pal.line))),
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(label, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color, fontFeatures: tabular)),
            Text('${(r * 100).abs().toStringAsFixed(1).replaceAll('.', ',')} % del Dinero de Venta',
                style: TextStyle(fontSize: 11, color: context.pal.muted)),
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

/// Barras horizontales: etiqueta, valor y barra proporcional.
class HBars extends StatelessWidget {
  final List<(Widget, String, String, double)> rows; // icono, etiqueta, valor, peso
  final Color? color;
  const HBars(this.rows, {super.key, this.color});

  @override
  Widget build(BuildContext context) {
    final max = rows.fold<double>(0, (a, r) => math.max(a, r.$4));
    return Column(children: [
      for (final (icon, label, value, w) in rows)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(children: [
            icon,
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
                    color: color ?? context.accentColor,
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
    final morning = context.accentColor.withValues(alpha: 0.45), night = context.accentColor;
    String k(double v) => v >= 1000 ? '\$${(v / 1000).toStringAsFixed(1).replaceAll('.', ',')} mil' : '\$${v.toStringAsFixed(0)}';
    return Column(children: [
      SizedBox(
        height: 160,
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          for (final (label, m, n) in days)
            Expanded(
              child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                Text(k(m + n), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Container(
                  width: 34,
                  height: max == 0 ? 0 : 100 * n / max,
                  decoration: BoxDecoration(color: night, borderRadius: const BorderRadius.vertical(top: Radius.circular(6))),
                ),
                Container(width: 34, height: max == 0 ? 0 : 100 * m / max, color: morning),
                const SizedBox(height: 6),
                Text(label, style: TextStyle(fontSize: 12, color: context.pal.muted)),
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
        Text(t, style: TextStyle(fontSize: 12, color: context.pal.muted)),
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
