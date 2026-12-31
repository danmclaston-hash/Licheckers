import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../i18n.dart';
import '../install/install_banner.dart';
import '../layout.dart';
import '../online/account.dart';
import '../online/choose_name_screen.dart';
import '../online/leave_screens.dart';
import '../online/security_screens.dart';
import '../top_bar.dart';
import '../tournament/tournaments_screen.dart';
import 'learn_screen.dart';
import 'play_home.dart';
import 'settings_screen.dart';

/// The shell: a slim rail on wide screens, a bottom bar on phones.
/// Only finished sections are shown, so nothing here is a dead end.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    // First things first: a new password after "forgot password"; an account
    // that is switched off; and a public name for a new player.
    if (ref.watch(newPasswordProvider)) return const ChangePasswordScreen(fromEmail: true);
    if (ref.watch(accountProvider.select((a) => a?.off)) == true) return const SwitchOnScreen();
    if (ref.watch(accountProvider.select((a) => a?.nameChosen)) == false) {
      return const ChooseNameScreen();
    }
    final items = [
      (Icons.sports_esports_outlined, Icons.sports_esports, l.navPlay),
      (Icons.emoji_events_outlined, Icons.emoji_events, l.navTournaments),
      (Icons.school_outlined, Icons.school, l.navLearn),
      (Icons.settings_outlined, Icons.settings, l.navSettings),
    ];
    final wide = MediaQuery.sizeOf(context).width >= kWideBreakpoint;
    final page = IndexedStack(index: _tab, children: const [
      PlayHome(),
      TournamentsScreen(),
      LearnScreen(),
      SettingsScreen(),
    ]);
    final scheme = Theme.of(context).colorScheme;
    if (wide) {
      return Scaffold(
        body: Column(children: [
          const InstallBanner(),
          const _DeletionBanner(),
          Expanded(child: Row(children: [
          NavigationRail(
            backgroundColor: scheme.surfaceContainer,
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            labelType: NavigationRailLabelType.all,
            leading: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: const Image(
                    image: AssetImage('assets/icon-64.png'), width: 40, height: 40),
              ),
            ),
            destinations: [
              for (final (icon, sel, label) in items)
                NavigationRailDestination(
                    icon: Icon(icon), selectedIcon: Icon(sel), label: Text(label)),
            ],
          ),
          Expanded(child: page),
          ])),
        ]),
      );
    }
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          const InstallBanner(),
          const _DeletionBanner(),
          Expanded(child: page),
        ]),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          for (final (icon, sel, label) in items)
            NavigationDestination(
                icon: Icon(icon), selectedIcon: Icon(sel), label: label),
        ],
      ),
    );
  }
}

/// Seen on every main page while an account waits to be deleted.
class _DeletionBanner extends StatelessWidget {
  const _DeletionBanner();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: KeepAccountNote(),
      );
}

/// The top bar (title, wallet, account) and centred, width-limited content.
class PageBody extends StatelessWidget {
  final String title;
  final List<Widget> children;

  /// Show the Licheckers logo and name instead of [title] (Play page).
  final bool brand;
  final double maxWidth;
  const PageBody({
    super.key,
    required this.title,
    required this.children,
    this.brand = false,
    this.maxWidth = 720,
  });

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              TopBar(title: title, brand: brand),
              const SizedBox(height: 16),
              ...children,
            ],
          ),
        ),
      );
}

class SectionCard extends StatelessWidget {
  final String? title;
  final Widget? trailing;
  final Widget child;
  const SectionCard({super.key, this.title, this.trailing, required this.child});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null)
                  Row(children: [
                    Expanded(
                      child: Text(title!,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600)),
                    ),
                    ?trailing,
                  ]),
                if (title != null) const SizedBox(height: 10),
                child,
              ],
            ),
          ),
        ),
      );
}
