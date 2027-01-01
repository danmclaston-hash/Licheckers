import 'package:flutter/material.dart';

import '../i18n.dart';
import '../places.dart';
import '../theme.dart';

/// The app colour sets, each shown as a small card in its own colours
/// (light and dark halves), so you see the choice before you pick it.
class StylePicker extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onPick;
  const StylePicker({super.key, required this.selected, required this.onPick});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = Theme.of(context);
    return Wrap(spacing: 10, runSpacing: 10, children: [
      for (final st in appStyles)
        Semantics(
          selected: st.id == selected,
          button: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => onPick(st.id),
            child: Container(
              width: 132,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    width: st.id == selected ? 2 : 1,
                    color: st.id == selected ? t.colorScheme.primary : t.colorScheme.outlineVariant),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    height: 44,
                    child: Row(children: [
                      for (final c in [st.light, st.dark])
                        Expanded(
                          child: Container(
                            color: c.bg,
                            padding: const EdgeInsets.all(6),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(height: 8, width: 30, color: c.primary),
                                  Row(children: [
                                    Container(height: 8, width: 14, color: c.card),
                                    const SizedBox(width: 3),
                                    Container(
                                        height: 8,
                                        width: 8,
                                        decoration:
                                            BoxDecoration(color: c.gold, shape: BoxShape.circle)),
                                  ]),
                                ]),
                          ),
                        ),
                    ]),
                  ),
                ),
                const SizedBox(height: 6),
                Row(children: [
                  Expanded(
                    child: Text(styleName(l, st.id),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.textTheme.labelLarge),
                  ),
                  if (st.id == selected)
                    Icon(Icons.check_circle, size: 18, color: t.colorScheme.primary),
                ]),
              ]),
            ),
          ),
        ),
    ]);
  }
}

class Swatch extends StatelessWidget {
  final Color a, b;
  const Swatch(this.a, this.b, {super.key});

  @override
  Widget build(BuildContext context) => Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(colors: [a, a, b, b], stops: const [0, .5, .5, 1]),
          border: Border.all(color: Theme.of(context).colorScheme.outline),
        ),
      );
}

/// The places, each with a small picture of a game played there.
class PlacePicker extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onPick;
  const PlacePicker({super.key, required this.selected, required this.onPick});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = Theme.of(context);
    return GridView.extent(
      maxCrossAxisExtent: 190,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: .84,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (final p in places)
          Semantics(
            selected: p.id == selected,
            button: true,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => onPick(p.id),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      width: p.id == selected ? 3 : 1,
                      color:
                          p.id == selected ? t.colorScheme.primary : t.colorScheme.outlineVariant),
                ),
                child: Column(children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: Image.asset('assets/art/small_${p.id}.webp',
                          fit: BoxFit.cover, width: double.infinity, excludeFromSemantics: true),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(children: [
                    Expanded(
                      child: Text(placeName(l, p.id),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: t.textTheme.labelLarge),
                    ),
                    if (p.id == selected)
                      Icon(Icons.check_circle, size: 18, color: t.colorScheme.primary),
                  ]),
                ]),
              ),
            ),
          ),
      ],
    );
  }
}
