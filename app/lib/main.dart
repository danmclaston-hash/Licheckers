import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'src/fonts.dart';
import 'src/i18n.dart';
import 'src/opening.dart';
import 'src/sounds.dart';
import 'src/online/cloud_sync.dart';
import 'src/online/config.dart';
import 'src/online/opener.dart';
import 'src/screens/home.dart';
import 'src/settings.dart';
import 'src/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  if (OnlineConfig.accounts) {
    // Accounts and payments. Skipped in builds without online settings,
    // so the app still works fully offline.
    await Supabase.initialize(
        url: OnlineConfig.supabaseUrl, publishableKey: OnlineConfig.supabaseAnonKey);
  }
  Sounds.instance.warmUp();
  runApp(ProviderScope(
    overrides: [prefsProvider.overrideWithValue(prefs)],
    child: const LicheckersApp(opening: true),
  ));
}

/// The app's navigator, so online games can open from anywhere.
final rootNavigator = GlobalKey<NavigatorState>();

class LicheckersApp extends ConsumerWidget {
  /// Play the logo animation first (a real start of the app).
  final bool opening;
  const LicheckersApp({super.key, this.opening = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(cloudSyncProvider); // keeps settings and progress in the account
    final s = ref.watch(settingsProvider);
    Sounds.instance
      ..sound = s.sound
      ..vibration = s.vibration
      ..material = s.shownPlace?.material;
    return MaterialApp(
      onGenerateTitle: (c) => c.l.appTitle,
      debugShowCheckedModeBanner: false,
      navigatorKey: rootNavigator,
      // Every text comes from lib/l10n. null locale = the phone's language.
      locale: s.locale == null ? null : Locale(s.locale!),
      supportedLocales: L.supportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      themeMode: s.themeMode,
      theme: appTheme(Brightness.light, s.appStyle, s.highContrast),
      darkTheme: appTheme(Brightness.dark, s.appStyle, s.highContrast),
      // Font size setting: scales every text in the app.
      builder: (context, child) => _FontGate(
        code: Localizations.localeOf(context).languageCode,
        child: MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(
                  textScaler: TextScaler.linear(s.textScale),
                  disableAnimations:
                      s.reduceMotion || MediaQuery.disableAnimationsOf(context)),
          child: Builder(builder: (context) {
            final app = OnlineGameOpener(navigator: rootNavigator, child: child!);
            return opening
                ? Opening(still: MediaQuery.disableAnimationsOf(context), child: app)
                : app;
          }),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

/// Loads the font a language needs (only Arabic so far) the first time that
/// language is shown, then redraws so the letters appear.
class _FontGate extends StatefulWidget {
  final String code;
  final Widget child;
  const _FontGate({required this.code, required this.child});

  @override
  State<_FontGate> createState() => _FontGateState();
}

class _FontGateState extends State<_FontGate> {
  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(_FontGate old) {
    super.didUpdateWidget(old);
    if (old.code != widget.code) _load();
  }

  Future<void> _load() async {
    await ensureFontsFor(widget.code);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
