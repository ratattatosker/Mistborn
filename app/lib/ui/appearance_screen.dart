import 'package:material_ui/material_ui.dart';

import '../data/repo.dart';
import 'style.dart';

/// Apariencia (D-12): temas con nombre, fondo, color de acento y letra.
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
            Panel('Temas', children: [
              SizedBox(
                height: 112,
                child: ListView(scrollDirection: Axis.horizontal, children: [
                  for (final (name, p) in presets) _preset(context, name, p, p.base == l.base && p.accent == l.accent),
                ]),
              ),
            ]),
            Panel('Fondo', children: [
              SegmentedButton<Base>(
                segments: [for (final b in Base.values) ButtonSegment(value: b, label: Text(baseLabels[b]!))],
                selected: {l.base},
                onSelectionChanged: (x) => _set(l.copyWith(base: x.first)),
              ),
            ]),
            Panel('Color de acento', children: [
              Wrap(spacing: 12, runSpacing: 12, children: [
                for (var i = 0; i < accents.length; i++)
                  Tooltip(
                    message: accents[i].$1,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => _set(l.copyWith(accent: i)),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: accents[i].$2,
                          shape: BoxShape.circle,
                          border: Border.all(color: i == l.accent ? Theme.of(context).colorScheme.onSurface : Colors.transparent, width: 3),
                        ),
                        child: i == l.accent ? const Icon(Icons.check, color: Colors.black87) : null,
                      ),
                    ),
                  ),
              ]),
            ]),
            Panel('Tamaño de letra', children: [
              SegmentedButton<int>(
                segments: [for (var i = 0; i < scales.length; i++) ButtonSegment(value: i, label: Text(scales[i].$1))],
                selected: {l.scale},
                onSelectionChanged: (x) => _set(l.copyWith(scale: x.first)),
              ),
            ]),
          ]),
        ),
      );

  Widget _preset(BuildContext context, String name, Look p, bool on) {
    final t = buildTheme(p);
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _set(p.copyWith(scale: look.value.scale)),
        child: Container(
          width: 92,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: t.scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: on ? p.color : t.dividerTheme.color!, width: on ? 2.5 : 1),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(height: 10, width: 46, decoration: BoxDecoration(color: p.color, borderRadius: BorderRadius.circular(5))),
            const SizedBox(height: 6),
            Container(height: 22, decoration: BoxDecoration(color: t.colorScheme.surface, borderRadius: BorderRadius.circular(6))),
            const Spacer(),
            Text(name,
                style: TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 12.5, color: p.base == Base.claro ? Colors.black87 : Colors.white)),
          ]),
        ),
      ),
    );
  }
}
