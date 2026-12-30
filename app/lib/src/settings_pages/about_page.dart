import 'package:flutter/material.dart';

import '../i18n.dart';
import '../install/install_banner.dart';
import 'parts.dart';

/// Must match `version` in pubspec.yaml (a test checks it).
const appVersion = '1.1.0';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = Theme.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Center(child: Image(image: AssetImage('assets/logo/logo.webp'), width: 170, height: 170)),
      Center(child: Text(l.appTitle, style: t.textTheme.headlineSmall)),
      Center(
          child: Text(l.versionIs(appVersion),
              style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant))),
      const SizedBox(height: 20),
      const Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: InstallTile()),
      SettingsGroup(children: [
        SettingsRow(icon: Icons.menu_book_outlined, title: l.aboutBook, sub: l.aboutBookSub),
        SettingsRow(
          icon: Icons.description_outlined,
          title: l.licences,
          sub: l.licencesSub,
          onTap: () => showLicensePage(
              context: context, applicationName: l.appTitle, applicationVersion: appVersion),
        ),
      ]),
    ]);
  }
}
