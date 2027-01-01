import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../i18n.dart';
import '../online/account_screen.dart';
import '../owner/owner_api.dart';
import '../owner/owner_screen.dart';
import '../settings.dart';
import '../settings_pages/about_page.dart';
import '../settings_pages/look_pages.dart';
import '../settings_pages/parts.dart';
import '../settings_pages/privacy_page.dart';
import '../top_bar.dart';
import 'home.dart';

/// One entry of the settings menu.
class _Entry {
  final IconData icon;
  final String title, sub;
  final Widget page;
  const _Entry(this.icon, this.title, this.sub, this.page);
}

/// The whole menu, in groups.
List<(String, List<_Entry>)> _menu(L l, AppSettings s) {
  final mode = switch (s.themeMode) {
    ThemeMode.system => l.themeSystem,
    ThemeMode.light => l.themeLight,
    ThemeMode.dark => l.themeDark,
  };
  final language = appLanguages
      .where((x) => x.$1 == s.locale)
      .map((x) => x.$2)
      .firstOrNull ?? l.languagePhone;
  return [
    (l.groupLook, [
      _Entry(Icons.palette_outlined, l.appearance, '${styleName(l, s.appStyle)} · $mode',
          const AppearancePage()),
      _Entry(Icons.grid_on, l.boardAndPieces,
          s.shownPlace != null
              ? '${l.viewPlaces} · ${placeName(l, s.place)}'
              : '${boardName(l, s.shownBoard.id)} · ${pieceName(l, s.shownPieces.id)}',
          const BoardPage()),
      _Entry(Icons.translate, l.language, language, const LanguagePage()),
    ]),
    (l.groupPlay, [
      _Entry(Icons.touch_app_outlined, l.playing, l.playingSub, const PlayingPage()),
      _Entry(
          s.sound ? Icons.volume_up_outlined : Icons.volume_off_outlined,
          l.sounds,
          '${l.soundsOnly}: ${s.sound ? l.on : l.off} · ${l.vibration}: ${s.vibration ? l.on : l.off}',
          const SoundPage()),
      _Entry(Icons.menu_book_outlined, l.rulesOfVariants, l.rulesMenuSub, const RulesPage()),
    ]),
    (l.groupYou, [
      _Entry(Icons.accessibility_new, l.accessibility, l.accessibilitySub,
          const AccessibilityPage()),
      _Entry(Icons.shield_outlined, l.privacy, l.privacySub, const PrivacyPage()),
      _Entry(Icons.info_outline, l.about, l.versionIs(appVersion), const AboutPage()),
    ]),
  ];
}

/// Settings: a short menu first. Each entry says what is chosen now and
/// opens its own page, so nobody meets every option at once. On wide
/// screens the menu stays on the left and the page opens beside it.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  static const _twoPanes = 760.0;
  int _open = 0;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final menu = _menu(l, ref.watch(settingsProvider));
    return LayoutBuilder(builder: (context, box) {
      final wide = box.maxWidth >= _twoPanes;
      var i = 0;
      final list = <Widget>[
        const AccountCard(),
        const SizedBox(height: 20),
        if (ref.watch(isOwnerProvider).valueOrNull ?? false)
          SettingsGroup(children: [
            SettingsRow(
              icon: Icons.admin_panel_settings_outlined,
              title: 'Owner',
              sub: 'Overview, fair play and payments',
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute<void>(builder: (_) => const OwnerScreen())),
            ),
          ]),
        for (final (title, entries) in menu)
          SettingsGroup(title: title, children: [
            for (final e in entries) _row(context, e, i++, wide),
          ]),
      ];
      if (!wide) return PageBody(title: l.navSettings, children: list);

      final entry = [for (final (_, e) in menu) ...e][_open];
      return Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
            child: Column(children: [
              TopBar(title: l.navSettings),
              const SizedBox(height: 16),
              Expanded(
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(
                    width: 340,
                    child: ListView(padding: const EdgeInsets.only(bottom: 32), children: list),
                  ),
                  const SizedBox(width: 28),
                  Expanded(
                    child: ListView(
                      key: ValueKey(_open), // a new page starts at its top
                      padding: const EdgeInsets.only(bottom: 32),
                      children: [
                        Text(entry.title, style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 14),
                        entry.page,
                      ],
                    ),
                  ),
                ]),
              ),
            ]),
          ),
        ),
      );
    });
  }

  Widget _row(BuildContext context, _Entry e, int i, bool wide) => SettingsRow(
        icon: e.icon,
        title: e.title,
        sub: e.sub,
        selected: wide && i == _open,
        onTap: () {
          if (wide) return setState(() => _open = i);
          Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: (_) => _SettingsPage(index: i)));
        },
      );
}

/// "Board and pieces" on its own screen, for example during a game. It
/// changes only what this player sees.
void openBoardSettings(BuildContext context) => _openPage<BoardPage>(context);
void openPrivacySettings(BuildContext context) => _openPage<PrivacyPage>(context);

void _openPage<T extends Widget>(BuildContext context) {
  final menu = _menu(context.l, const AppSettings());
  final index = [for (final (_, e) in menu) ...e].indexWhere((e) => e.page is T);
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _SettingsPage(index: index)));
}

/// A settings page on its own screen (phones).
class _SettingsPage extends ConsumerWidget {
  final int index;
  const _SettingsPage({required this.index});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Read here, so changing the language also changes this title.
    final entry = [
      for (final (_, e) in _menu(context.l, ref.watch(settingsProvider))) ...e
    ][index];
    return Scaffold(
      appBar: AppBar(title: Text(entry.title)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 32), children: [entry.page]),
          ),
        ),
      ),
    );
  }
}
