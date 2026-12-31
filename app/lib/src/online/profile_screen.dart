import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../avatar.dart';
import '../friends/friends_screen.dart';
import '../friends/player_screen.dart';
import '../i18n.dart';
import '../push/notify_row.dart';
import '../screens/settings_screen.dart' show openPrivacySettings;
import '../settings_pages/parts.dart';
import '../tournament/tournament_rules.dart' show ugx;
import 'account.dart';
import 'account_screen.dart';
import 'choose_name_screen.dart';
import 'leave_screens.dart';
import 'picture_screen.dart';
import 'security_screens.dart';
import 'wallet.dart';

/// Everything about my account, in one place: what others see, how I sign
/// in, my money, my data, and leaving.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final t = Theme.of(context);
    final a = ref.watch(accountProvider);
    if (a == null) return const SignInScreen();
    final bal = ref.watch(balanceProvider);
    void open(Widget page) =>
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
    return Scaffold(
      appBar: AppBar(title: Text(l.account)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(padding: const EdgeInsets.all(16), children: [
            if (a.deleteAfter != null) const KeepAccountNote(),
            Center(
              child: Semantics(
                button: true,
                label: l.profilePicture,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => editPicture(context, ref),
                  child: Stack(children: [
                    Avatar(a.username, path: a.avatar, radius: 46),
                    PositionedDirectional(
                      end: 0,
                      bottom: 0,
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor: t.colorScheme.surface,
                        child: Icon(Icons.photo_camera_outlined,
                            size: 18, color: t.colorScheme.primary),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(a.username, textAlign: TextAlign.center, style: t.textTheme.headlineSmall),
            Text(a.email,
                textAlign: TextAlign.center,
                style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 20),
            SettingsGroup(title: l.profile, children: [
              SettingsRow(
                icon: Icons.badge_outlined,
                title: l.myPage,
                sub: l.myPageSub,
                onTap: () => open(PlayerScreen(id: a.id)),
              ),
              SettingsRow(
                icon: Icons.photo_camera_outlined,
                title: l.profilePicture,
                onTap: () => editPicture(context, ref),
              ),
              SettingsRow(
                icon: Icons.edit_outlined,
                title: l.changeUsername,
                sub: a.username,
                onTap: () => open(const ChooseNameScreen(change: true)),
              ),
            ]),
            SettingsGroup(children: [
              SettingsRow(
                icon: Icons.account_balance_wallet_outlined,
                title: l.wallet,
                sub: bal.maybeWhen(data: ugx, orElse: () => '…'),
                onTap: () => open(const WalletScreen()),
              ),
              SettingsRow(
                icon: Icons.group_outlined,
                title: l.friends,
                sub: l.friendsRowSub,
                onTap: () => open(const FriendsScreen()),
              ),
              SettingsRow(
                icon: Icons.shield_outlined,
                title: l.privacy,
                sub: l.privacySub,
                onTap: () => openPrivacySettings(context),
              ),
            ]),
            const NotifyRow(),
            SettingsGroup(title: l.security, children: [
              if (a.hasPassword)
                SettingsRow(
                  icon: Icons.mail_outline,
                  title: l.changeEmail,
                  sub: a.email,
                  onTap: () => open(const ChangeEmailScreen()),
                ),
              SettingsRow(
                icon: Icons.lock_outline,
                title: a.hasPassword ? l.changePassword : l.setPassword,
                sub: a.hasPassword ? null : l.setPasswordSub,
                onTap: () => open(const ChangePasswordScreen()),
              ),
              SettingsRow(
                icon: Icons.phonelink_erase_outlined,
                title: l.signOutOthers,
                sub: l.signOutOthersSub,
                onTap: () => _others(context, ref),
              ),
            ]),
            const YourDataGroup(),
            SettingsGroup(children: [
              SettingsRow(
                icon: Icons.logout,
                title: l.signOut,
                sub: l.signOutKeeps,
                onTap: () => _signOut(context, ref, a.username),
              ),
            ]),
            const LeaveGroup(),
          ]),
        ),
      ),
    );
  }

  Future<void> _others(BuildContext context, WidgetRef ref) async {
    final l = context.l;
    final say = ScaffoldMessenger.of(context);
    try {
      await ref.read(accountProvider.notifier).signOutOthers();
      say.showSnackBar(SnackBar(content: Text(l.othersOut)));
    } catch (_) {
      say.showSnackBar(SnackBar(content: Text(l.errGeneric)));
    }
  }

  /// Ask first, in the app's own style, then go back to the main page.
  Future<void> _signOut(BuildContext context, WidgetRef ref, String name) async {
    final l = context.l;
    final yes = await showModalBottomSheet<bool>(
      context: context,
      constraints: const BoxConstraints(maxWidth: 480),
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.signOutAsk(name),
                    textAlign: TextAlign.center, style: Theme.of(c).textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(l.signOutKeeps, textAlign: TextAlign.center),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () => Navigator.pop(c, true),
                  icon: const Icon(Icons.logout),
                  label: Text(l.signOut),
                ),
                const SizedBox(height: 8),
                TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
              ]),
        ),
      ),
    );
    if (yes != true) return;
    await ref.read(accountProvider.notifier).signOut();
    if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  }
}

/// Download everything the server knows about me.
class YourDataGroup extends ConsumerWidget {
  const YourDataGroup({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => SettingsGroup(
        title: context.l.yourData,
        children: [
          SettingsRow(
            icon: Icons.download_outlined,
            title: context.l.downloadData,
            sub: context.l.downloadDataSub,
            onTap: () => _download(context, ref),
          ),
        ],
      );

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
