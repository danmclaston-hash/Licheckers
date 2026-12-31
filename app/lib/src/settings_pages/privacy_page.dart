import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../i18n.dart';
import '../online/account.dart';
import '../online/account_screen.dart';
import '../online/config.dart';
import '../settings.dart';
import 'parts.dart';

/// What others can see, your data, and leaving.
class PrivacyPage extends ConsumerWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final s = ref.watch(settingsProvider);
    final a = ref.watch(accountProvider);
    void open(Widget page) => Navigator.of(context, rootNavigator: true)
        .push(MaterialPageRoute<void>(builder: (_) => page));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SettingsNote(icon: Icons.visibility_outlined, text: l.privacyWho),
      SettingsGroup(children: [
        SettingsSwitch(
          title: l.chatOn,
          sub: l.chatOnSub,
          value: s.chat,
          onChanged: (v) =>
              ref.read(settingsProvider.notifier).change((x) => x.copyWith(chat: v)),
        ),
        SettingsSwitch(
          title: l.voiceSetting,
          sub: l.voiceSettingSub,
          value: s.voice,
          onChanged: (v) =>
              ref.read(settingsProvider.notifier).change((x) => x.copyWith(voice: v)),
        ),
        SettingsSwitch(
          title: l.setWatch,
          sub: l.setWatchSub,
          value: s.letWatch,
          onChanged: (v) =>
              ref.read(settingsProvider.notifier).change((x) => x.copyWith(letWatch: v)),
        ),
        SettingsRow(
          icon: Icons.policy_outlined,
          title: l.privacyPolicy,
          sub: l.privacyPolicySub,
          onTap: () => launchUrl(Uri.parse(OnlineConfig.siteUrl).resolve('privacy.html')),
        ),
      ]),
      if (OnlineConfig.accounts && a == null)
        SettingsGroup(title: l.yourData, children: [
          SettingsRow(
              icon: Icons.login,
              title: l.signIn,
              sub: l.privacySignIn,
              onTap: () => open(const SignInScreen())),
        ]),
      if (a != null) ...[
        SettingsGroup(title: l.yourData, children: [
          SettingsRow(
            icon: Icons.download_outlined,
            title: l.downloadData,
            sub: l.downloadDataSub,
            onTap: () => _download(context, ref),
          ),
        ]),
        SettingsGroup(children: [
          SettingsRow(
            icon: Icons.delete_outline,
            title: l.deleteAccount,
            sub: a.deleteAfter == null
                ? l.deleteAccountSub
                : l.deleteOn(MaterialLocalizations.of(context).formatMediumDate(a.deleteAfter!)),
            danger: true,
            onTap: () => open(const DeleteAccountScreen()),
          ),
        ]),
      ],
    ]);
  }

  Future<void> _download(BuildContext context, WidgetRef ref) async {
    final l = context.l;
    final say = ScaffoldMessenger.of(context);
    try {
      final data = await ref.read(accountProvider.notifier).myData();
      await FilePicker.saveFile(
        fileName: 'licheckers-my-data.json',
        mimeType: 'application/json',
        bytes: utf8.encode(const JsonEncoder.withIndent('  ').convert(data)),
      );
    } catch (_) {
      say.showSnackBar(SnackBar(content: Text(l.errGeneric)));
    }
  }
}
