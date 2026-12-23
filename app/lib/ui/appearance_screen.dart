import 'package:material_ui/material_ui.dart';

import '../data/repo.dart';
import 'icons.dart';
import 'style.dart';

/// Apariencia (D-15): temas completos, color principal y tamaño de letra.
class AppearanceScreen extends StatelessWidget {
  final Repo repo;
  const AppearanceScreen(this.repo, {super.key});

  void _set(Look l) {
    look.value = l;
    repo.setSetting('look', l.encode());
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Look>(
        valueListenable: look,
        builder: (context, l, _) => Scaffold(
          appBar: AppBar(title: const Text('Apariencia')),
          body: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
            Panel('Tema', children: [
              for (var row = 0; row < skins.length; row += 3)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(children: [
                    for (var i = row; i < row + 3; i++) ...[
                      if (i > row) const SizedBox(width: 10),
                      Expanded(child: _skin(context, i, i == l.skin)),
                    ],
                  ]),
                ),
            ]),
            Panel('Color principal', children: [
              Wrap(spacing: 10, runSpacing: 10, crossAxisAlignment: WrapCrossAlignment.center, children: [
                ChoiceChip(
                  label: Text(accents[0].$1),
                  selected: l.accent == 0,
                  showCheckmark: false,
                  labelStyle: ts(15, FontWeight.w600, l.accent == 0 ? context.onAccent : context.pal.ink),
                  selectedColor: context.accentColor,
                  onSelected: (_) => _set(l.copyWith(accent: 0)),
                ),
                for (final (i, (name, c)) in accents.indexed)
                  if (c != null)
                    Tooltip(
                      message: name,
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => _set(l.copyWith(accent: i)),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: Border.all(color: context.pal.line)),
                          child: i == l.accent ? Icon(Ic.check, color: inkOn(c), semanticLabel: 'elegido') : null,
                        ),
                      ),
                    ),
              ]),
            ]),
            Panel('Tamaño de letra', children: [
              SegmentedButton<int>(
                showSelectedIcon: false,
                segments: [for (final (i, (name, _)) in scales.indexed) ButtonSegment(value: i, label: Text(name))],
                selected: {l.scale},
                onSelectionChanged: (x) => _set(l.copyWith(scale: x.first)),
              ),
            ]),
          ]),
        ),
      );

  /// El tema en miniatura: la cuenta del turno con sus colores.
  Widget _skin(BuildContext context, int i, bool on) {
    final k = skins[i];
    Widget bar(Color c, double width, [double height = 7]) => Align(
          alignment: Alignment.centerRight,
          child: FractionallySizedBox(
            widthFactor: width,
            child: Container(height: height, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(3))),
          ),
        );
    return Semantics(
      selected: on,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _set(Look(skin: i, scale: look.value.scale)),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: k.bg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: on ? context.accentColor : context.pal.line, width: on ? 3 : 1),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: k.card, borderRadius: BorderRadius.circular(8)),
              child: Column(children: [
                bar(k.ink, 0.6),
                const SizedBox(height: 5),
                bar(k.gasto, 0.4),
                const SizedBox(height: 5),
                bar(k.reinversion, 0.5),
                const SizedBox(height: 6),
                bar(k.accent, 1, 16),
              ]),
            ),
            const SizedBox(height: 7),
            Text(k.name, style: ts(15, FontWeight.w700, k.ink)),
          ]),
        ),
      ),
    );
  }
}
