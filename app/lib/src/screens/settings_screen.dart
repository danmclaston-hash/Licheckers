import 'package:checkers_core/checkers_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../online/account_screen.dart';

import '../board_view.dart';
import '../i18n.dart';
import '../install/install_banner.dart';
import '../info_tip.dart';
import '../settings.dart';
import '../theme.dart';
import 'home.dart';
import 'learn_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final set = ref.read(settingsProvider.notifier).change;
    final l = context.l;
    final current = Localizations.localeOf(context).languageCode;
    final preview = Position.fromRows(Variants.english, const [
      '........', '..b.b...', '.....B..', '........',
      '...w....', '..W.....', '.w.w....', '........',
    ], white);

    return PageBody(title: l.navSettings, children: [
      const AccountCard(),
      const SizedBox(height: 8),
      // Language first: someone who cannot read the current language must
      // still find it. The globe icon and the names in their own language help.
      SectionCard(
        title: l.language,
        trailing: const Icon(Icons.language),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Wrap(spacing: 8, runSpacing: 8, children: [
            ChoiceChip(
              label: Text(l.languagePhone),
              selected: s.locale == null,
              onSelected: (_) => set((x) => x.copyWith(locale: () => null)),
            ),
            for (final (code, name) in appLanguages)
              ChoiceChip(
                label: Text(name),
                selected: s.locale == code,
                onSelected: (_) => set((x) => x.copyWith(locale: () => code)),
              ),
          ]),
          if (current != 'en')
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(l.translationNote,
                  style: Theme.of(context).textTheme.bodySmall),
            ),
        ]),
      ),
      SectionCard(
        title: l.display,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.appColours, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          _StylePicker(
            selected: s.appStyle,
            onPick: (id) => set((x) => x.copyWith(appStyle: id)),
          ),
          const SizedBox(height: 16),
          SegmentedButton<ThemeMode>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: ThemeMode.system, label: Text(l.themeSystem)),
              ButtonSegment(value: ThemeMode.light, label: Text(l.themeLight)),
              ButtonSegment(value: ThemeMode.dark, label: Text(l.themeDark)),
            ],
            selected: {s.themeMode},
            onSelectionChanged: (v) =>
                set((x) => x.copyWith(themeMode: v.first)),
          ),
          const SizedBox(height: 16),
          Row(children: [
            Text(l.textSize, style: Theme.of(context).textTheme.bodyMedium),
            Expanded(
              child: Slider(
                value: s.textScale,
                min: 0.85,
                max: 1.4,
                divisions: 11,
                label: '${(s.textScale * 100).round()}%',
                onChanged: (v) => set((x) => x.copyWith(textScale: v)),
              ),
            ),
          ]),
          const InstallTile(),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.showInfo),
            subtitle: Text(l.showInfoSub),
            value: s.showInfo,
            onChanged: (v) => set((x) => x.copyWith(showInfo: v)),
          ),
        ]),
      ),
      SectionCard(
        title: l.boardAndPieces,
        trailing: InfoTip(title: l.yourLookTitle, text: l.yourLookText),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 260),
              child: BoardView(
                position: preview,
                theme: boardThemeById(s.boardTheme),
                style: pieceStyleById(s.pieceStyle),
                squareNames: s.squareNames,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(l.board, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 6),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final t in boardThemes)
              ChoiceChip(
                avatar: _Swatch(t.lightA, t.darkB),
                label: Text(boardName(l, t.id)),
                selected: s.boardTheme == t.id,
                onSelected: (_) => set((x) => x.copyWith(boardTheme: t.id)),
              ),
          ]),
          const SizedBox(height: 14),
          Text(l.pieces, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 6),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final p in pieceStyles)
              ChoiceChip(
                avatar: _Swatch(p.whiteA, p.blackA),
                label: Text(pieceName(l, p.id)),
                selected: s.pieceStyle == p.id,
                onSelected: (_) => set((x) => x.copyWith(pieceStyle: p.id)),
              ),
          ]),
          const SizedBox(height: 14),
          Text(l.squareNumbers, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 6),
          SegmentedButton<SquareNames>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: SquareNames.off, label: Text(l.namesOff)),
              ButtonSegment(value: SquareNames.edges, label: Text(l.namesEdges)),
              ButtonSegment(value: SquareNames.all, label: Text(l.namesAll)),
            ],
            selected: {s.squareNames},
            onSelectionChanged: (v) => set((x) => x.copyWith(squareNames: v.first)),
          ),
        ]),
      ),
      SectionCard(
        title: l.sectionGame,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.sounds),
            subtitle: Text(l.soundsSub),
            value: s.sound,
            onChanged: (v) => set((x) => x.copyWith(sound: v)),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.showLegal),
            subtitle: Text(l.showLegalSub),
            value: s.showLegalMoves,
            onChanged: (v) => set((x) => x.copyWith(showLegalMoves: v)),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.premoveTitle),
            subtitle: Text(l.premoveSub),
            value: s.premove,
            onChanged: (v) => set((x) => x.copyWith(premove: v)),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.autoCaptureTitle),
            subtitle: Text(l.autoCaptureSub),
            value: s.autoCapture,
            onChanged: (v) => set((x) => x.copyWith(autoCapture: v)),
          ),
          const SizedBox(height: 8),
          Text(l.pieceAnimation, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 8),
          SegmentedButton<int>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: 0, label: Text(l.animOff)),
              ButtonSegment(value: 120, label: Text(l.animFast)),
              ButtonSegment(value: 220, label: Text(l.animNormal)),
              ButtonSegment(value: 380, label: Text(l.animSlow)),
            ],
            selected: {s.animMs},
            onSelectionChanged: (v) => set((x) => x.copyWith(animMs: v.first)),
          ),
        ]),
      ),
      // Reference reading last: the choices people change most come first.
      SectionCard(
        title: l.rulesOfVariants,
        trailing: InfoTip(title: l.rulesOfVariants, text: l.rulesOfVariantsSub),
        child: const VariantList(),
      ),
    ]);
  }
}

/// The app colour sets, each shown as a small card in its own colours
/// (light and dark halves), so you see the choice before you pick it.
class _StylePicker extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onPick;
  const _StylePicker({required this.selected, required this.onPick});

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

class _Swatch extends StatelessWidget {
  final Color a, b;
  const _Swatch(this.a, this.b);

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
