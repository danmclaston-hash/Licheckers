import 'package:checkers_core/checkers_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../board_view.dart';
import '../i18n.dart';
import '../screens/learn_screen.dart';
import '../places.dart';
import '../settings.dart';
import '../sounds.dart';
import '../game_controller.dart' show GameSound;
import '../theme.dart';
import 'parts.dart';
import 'pickers.dart';

// Settings that change how the app looks, sounds and plays. All of them are
// saved on this device and work offline.

typedef _Set = void Function(AppSettings Function(AppSettings));

abstract class _Page extends ConsumerWidget {
  const _Page({super.key});
  List<Widget> rows(BuildContext context, L l, AppSettings s, _Set set);

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: rows(context, context.l, ref.watch(settingsProvider),
            ref.read(settingsProvider.notifier).change),
      );
}

class AppearancePage extends _Page {
  const AppearancePage({super.key});
  @override
  List<Widget> rows(BuildContext context, L l, AppSettings s, _Set set) => [
        SettingsGroup(children: [
          SettingsBlock(
            label: l.appColours,
            child: StylePicker(
                selected: s.appStyle, onPick: (id) => set((x) => x.copyWith(appStyle: id))),
          ),
          SettingsBlock(
            label: l.lightOrDark,
            child: SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: ThemeMode.system, label: Text(l.themeSystem)),
                ButtonSegment(value: ThemeMode.light, label: Text(l.themeLight)),
                ButtonSegment(value: ThemeMode.dark, label: Text(l.themeDark)),
              ],
              selected: {s.themeMode},
              onSelectionChanged: (v) => set((x) => x.copyWith(themeMode: v.first)),
            ),
          ),
        ]),
      ];
}

class BoardPage extends _Page {
  const BoardPage({super.key});

  static final _sample = Position.fromRows(Variants.english, const [
    '........', '..b.b...', '.....B..', '........',
    '...w....', '..W.....', '.w.w....', '........',
  ], white);

  @override
  List<Widget> rows(BuildContext context, L l, AppSettings s, _Set set) => [
        Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: s.shownPlace == null ? 280 : 420),
            child: OnTable(
              place: s.shownPlace,
              child: BoardView(
                position: _sample,
                theme: s.shownBoard,
                style: s.shownPieces, view3d: s.shown3d,
                squareNames: s.squareNames,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (s.highContrast) SettingsNote(icon: Icons.contrast, text: l.contrastWins),
        SettingsGroup(children: [
          SettingsBlock(
            label: l.boardView,
            child: SegmentedButton<BoardLook>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: BoardLook.flat, label: Text(l.viewFlat)),
                ButtonSegment(value: BoardLook.seat, label: Text(l.view3d)),
                ButtonSegment(value: BoardLook.place, label: Text(l.viewPlaces)),
              ],
              selected: {s.look},
              onSelectionChanged: (v) => set((x) => x.copyWith(look: v.first)),
            ),
          ),
          if (s.look == BoardLook.place)
            SettingsBlock(
              label: l.choosePlace,
              child: PlacePicker(
                  selected: s.place, onPick: (id) => set((x) => x.copyWith(place: id))),
            )
          else ...[
          SettingsBlock(
            label: l.board,
            child: Wrap(spacing: 8, runSpacing: 8, children: [
              for (final t in boardThemes)
                ChoiceChip(
                  avatar: Swatch(t.lightA, t.darkB),
                  label: Text(boardName(l, t.id)),
                  selected: s.boardTheme == t.id,
                  onSelected: (_) => set((x) => x.copyWith(boardTheme: t.id)),
                ),
            ]),
          ),
          SettingsBlock(
            label: l.pieces,
            child: Wrap(spacing: 8, runSpacing: 8, children: [
              for (final p in pieceStyles)
                ChoiceChip(
                  avatar: Swatch(p.whiteA, p.blackA),
                  label: Text(pieceName(l, p.id)),
                  selected: s.pieceStyle == p.id,
                  onSelected: (_) => set((x) => x.copyWith(pieceStyle: p.id)),
                ),
            ]),
          ),
          ],
          SettingsBlock(
            label: l.squareNumbers,
            child: SegmentedButton<SquareNames>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: SquareNames.off, label: Text(l.namesOff)),
                ButtonSegment(value: SquareNames.edges, label: Text(l.namesEdges)),
                ButtonSegment(value: SquareNames.all, label: Text(l.namesAll)),
              ],
              selected: {s.squareNames},
              onSelectionChanged: (v) => set((x) => x.copyWith(squareNames: v.first)),
            ),
          ),
        ]),
        Text(l.yourLookText, style: Theme.of(context).textTheme.bodySmall),
      ];
}

class PlayingPage extends _Page {
  const PlayingPage({super.key});
  @override
  List<Widget> rows(BuildContext context, L l, AppSettings s, _Set set) => [
        SettingsGroup(children: [
          SettingsSwitch(
            title: l.showLegal,
            sub: l.showLegalSub,
            value: s.showLegalMoves,
            onChanged: (v) => set((x) => x.copyWith(showLegalMoves: v)),
          ),
          SettingsSwitch(
            title: l.confirmMoveTitle,
            sub: l.confirmMoveSub,
            value: s.confirmMoves,
            onChanged: (v) => set((x) => x.copyWith(confirmMoves: v)),
          ),
          SettingsSwitch(
            title: l.premoveTitle,
            sub: l.premoveSub,
            value: s.premove,
            onChanged: (v) => set((x) => x.copyWith(premove: v)),
          ),
          SettingsSwitch(
            title: l.autoCaptureTitle,
            sub: l.autoCaptureSub,
            value: s.autoCapture,
            onChanged: (v) => set((x) => x.copyWith(autoCapture: v)),
          ),
          SettingsBlock(
            label: l.pieceAnimation,
            child: SegmentedButton<int>(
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
          ),
        ]),
      ];
}

class SoundPage extends _Page {
  const SoundPage({super.key});
  @override
  List<Widget> rows(BuildContext context, L l, AppSettings s, _Set set) => [
        SettingsGroup(children: [
          SettingsSwitch(
            title: l.soundsOnly,
            sub: l.soundsSub,
            value: s.sound,
            onChanged: (v) {
              set((x) => x.copyWith(sound: v));
              Sounds.instance.sound = v;
              if (v) Sounds.instance.play(GameSound.move); // hear it at once
            },
          ),
          SettingsSwitch(
            title: l.vibration,
            sub: l.vibrationSub,
            value: s.vibration,
            onChanged: (v) => set((x) => x.copyWith(vibration: v)),
          ),
        ]),
      ];
}

class LanguagePage extends _Page {
  const LanguagePage({super.key});
  @override
  List<Widget> rows(BuildContext context, L l, AppSettings s, _Set set) => [
        SettingsGroup(children: [
          for (final (code, name) in [(null, l.languagePhone), ...appLanguages])
            ListTile(
              shape: const RoundedRectangleBorder(),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
              selected: s.locale == code,
              trailing: s.locale == code ? const Icon(Icons.check_circle) : null,
              onTap: () => set((x) => x.copyWith(locale: () => code)),
            ),
        ]),
        if (Localizations.localeOf(context).languageCode != 'en')
          Text(l.translationNote, style: Theme.of(context).textTheme.bodySmall),
      ];
}

class AccessibilityPage extends _Page {
  const AccessibilityPage({super.key});
  @override
  List<Widget> rows(BuildContext context, L l, AppSettings s, _Set set) => [
        SettingsGroup(children: [
          SettingsBlock(
            label: '${l.textSize}: ${(s.textScale * 100).round()}%',
            child: Slider(
              value: s.textScale,
              min: 0.85,
              max: 1.4,
              divisions: 11,
              label: '${(s.textScale * 100).round()}%',
              onChanged: (v) => set((x) => x.copyWith(textScale: v)),
            ),
          ),
          SettingsSwitch(
            title: l.highContrast,
            sub: l.highContrastSub,
            value: s.highContrast,
            onChanged: (v) => set((x) => x.copyWith(highContrast: v)),
          ),
          SettingsSwitch(
            title: l.reduceMotion,
            sub: l.reduceMotionSub,
            value: s.reduceMotion,
            onChanged: (v) => set((x) => x.copyWith(reduceMotion: v)),
          ),
          SettingsSwitch(
            title: l.confirmMoveTitle,
            sub: l.confirmMoveSub,
            value: s.confirmMoves,
            onChanged: (v) => set((x) => x.copyWith(confirmMoves: v)),
          ),
          SettingsSwitch(
            title: l.showInfo,
            sub: l.showInfoSub,
            value: s.showInfo,
            onChanged: (v) => set((x) => x.copyWith(showInfo: v)),
          ),
        ]),
      ];
}

class RulesPage extends StatelessWidget {
  const RulesPage({super.key});
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l.rulesOfVariantsSub),
          const SizedBox(height: 14),
          const VariantList(),
        ],
      );
}
