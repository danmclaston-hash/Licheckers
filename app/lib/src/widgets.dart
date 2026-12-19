import 'package:flutter/material.dart';

// Small building blocks shared by many pages, so cards and choices look
// the same everywhere.

/// A rounded icon on a tinted square: the mark of each way to play.
class IconBadge extends StatelessWidget {
  final IconData icon;
  final Color? colour;
  const IconBadge(this.icon, {super.key, this.colour});

  @override
  Widget build(BuildContext context) {
    final c = colour ?? Theme.of(context).colorScheme.primary;
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: c.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: c, size: 22),
    );
  }
}

/// A card's heading: badge, title, a line under it, and an optional end.
class CardHeading extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? sub;
  final Widget? trailing;
  final Color? colour;
  const CardHeading(
      {super.key, required this.icon, required this.title, this.sub, this.trailing, this.colour});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Row(children: [
      IconBadge(icon, colour: colour),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: t.textTheme.titleMedium),
          if (sub != null)
            Text(sub!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        ]),
      ),
      // The end part may shrink (long words in some languages), never
      // push the row past the card.
      if (trailing != null) Flexible(child: trailing!),
    ]);
  }
}

/// One big choice inside a card: a large label and a small line under it.
class ChoiceTile extends StatelessWidget {
  final String label;
  final String? sub;
  final VoidCallback onTap;
  final bool strong;

  /// On a tinted card: use the plain card colour so the tile stands out.
  final bool onTint;
  const ChoiceTile(
      {super.key,
      required this.label,
      this.sub,
      required this.onTap,
      this.strong = false,
      this.onTint = false});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = t.colorScheme;
    return Material(
      color: strong
          ? s.primary
          : onTint
              ? s.surfaceContainer
              : s.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label,
                  maxLines: 1,
                  style: t.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: strong ? s.onPrimary : s.onSurface,
                      fontFeatures: const [FontFeature.tabularFigures()])),
            ),
            if (sub != null)
              Text(sub!,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: t.textTheme.bodySmall?.copyWith(
                      color: strong ? s.onPrimary : s.onSurfaceVariant)),
          ]),
        ),
      ),
    );
  }
}

/// Lays out choices in equal columns.
class ChoiceGrid extends StatelessWidget {
  final List<Widget> children;
  final int columns;
  const ChoiceGrid({super.key, required this.children, this.columns = 3});

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += columns) {
      if (i > 0) rows.add(const SizedBox(height: 8));
      rows.add(IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (var j = i; j < i + columns; j++) ...[
            if (j > i) const SizedBox(width: 8),
            Expanded(child: j < children.length ? children[j] : const SizedBox()),
          ],
        ]),
      ));
    }
    return Column(children: rows);
  }
}

