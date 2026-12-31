import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import '../i18n.dart';
import '../settings_pages/parts.dart';
import 'account.dart';

/// The two ways to leave, side by side, so nobody deletes an account who only
/// wants a break. On the profile and on the privacy page.
class LeaveGroup extends ConsumerWidget {
  const LeaveGroup({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(accountProvider);
    if (a == null) return const SizedBox.shrink();
    final l = context.l;
    void open(Widget page) => Navigator.of(context, rootNavigator: true)
        .push(MaterialPageRoute<void>(builder: (_) => page));
    return SettingsGroup(title: l.leaveTitle, children: [
      if (a.deleteAfter == null)
        SettingsRow(
          icon: Icons.pause_circle_outline,
          title: l.switchOff,
          sub: l.switchOffSub,
          onTap: () => open(const SwitchOffScreen()),
        ),
      SettingsRow(
        icon: Icons.delete_outline,
        title: l.deleteAccount,
        sub: a.deleteAfter == null
            ? l.deleteAccountSub
            : l.deleteOn(MaterialLocalizations.of(context).formatMediumDate(a.deleteAfter!)),
        danger: true,
        onTap: () => open(const DeleteAccountScreen()),
      ),
    ]);
  }
}

/// Take a break: what happens, and one button.
class SwitchOffScreen extends ConsumerStatefulWidget {
  const SwitchOffScreen({super.key});

  @override
  ConsumerState<SwitchOffScreen> createState() => _SwitchOffScreenState();
}

class _SwitchOffScreenState extends ConsumerState<SwitchOffScreen> {
  bool _busy = false;
  String? _error;

  Future<void> _off() async {
    final l = context.l;
    final say = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(accountProvider.notifier).switchOff();
      nav.popUntil((r) => r.isFirst);
      say.showSnackBar(
          SnackBar(duration: const Duration(seconds: 8), content: Text(l.switchedOff)));
    } on PostgrestException catch (e) {
      _error = deletionProblem(l, e);
    } catch (_) {
      _error = l.errGeneric;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.switchOff)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 32), children: [
              SettingsGroup(children: [
                SettingsRow(
                    icon: Icons.visibility_off_outlined, title: l.offStep1, sub: l.offStep1Sub),
                SettingsRow(
                    icon: Icons.inventory_2_outlined, title: l.offStep2, sub: l.offStep2Sub),
                SettingsRow(icon: Icons.login, title: l.offStep3, sub: l.offStep3Sub),
              ]),
              if (_error != null)
                SettingsNote(icon: Icons.error_outline, text: _error!, danger: true),
              FilledButton.icon(
                onPressed: _busy ? null : _off,
                icon: const Icon(Icons.pause_circle_outline),
                label: Text(l.switchOffNow),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Signed in to an account that is switched off: the only page there is,
/// until the player switches it on or signs out.
class SwitchOnScreen extends ConsumerStatefulWidget {
  const SwitchOnScreen({super.key});

  @override
  ConsumerState<SwitchOnScreen> createState() => _SwitchOnScreenState();
}

class _SwitchOnScreenState extends ConsumerState<SwitchOnScreen> {
  bool _busy = false;
  String? _error;

  Future<void> _on() async {
    final l = context.l;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(accountProvider.notifier).switchOn();
    } catch (_) {
      _error = l.errGeneric;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const Center(
                  child: Image(
                      image: AssetImage('assets/logo/logo.webp'), width: 120, height: 120),
                ),
                Text(l.welcomeBack,
                    textAlign: TextAlign.center, style: t.textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(l.isOff, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                if (_error != null)
                  SettingsNote(icon: Icons.error_outline, text: _error!, danger: true),
                FilledButton(onPressed: _busy ? null : _on, child: Text(l.switchOn)),
                const SizedBox(height: 8),
                TextButton(
                    onPressed: () => ref.read(accountProvider.notifier).signOut(),
                    child: Text(l.signOut)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Your account will be deleted on ...": with a button to keep it.
class KeepAccountNote extends ConsumerWidget {
  const KeepAccountNote({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final at = ref.watch(accountProvider)?.deleteAfter;
    if (at == null) return const SizedBox.shrink();
    final l = context.l;
    return SettingsNote(
      icon: Icons.schedule,
      danger: true,
      text: l.deleteOn(MaterialLocalizations.of(context).formatMediumDate(at)),
      action: FilledButton(
        onPressed: () async {
          final say = ScaffoldMessenger.of(context);
          try {
            await ref.read(accountProvider.notifier).keepAccount();
            say.showSnackBar(SnackBar(content: Text(l.accountKept)));
          } catch (_) {
            say.showSnackBar(SnackBar(content: Text(l.errGeneric)));
          }
        },
        child: Text(l.keepAccount),
      ),
    );
  }
}

/// Delete my account: what goes, what stays, and typing your own name so it
/// never happens by accident.
class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  final _name = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    final l = context.l;
    final say = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final dates = MaterialLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final at = await ref.read(accountProvider.notifier).requestDeletion();
      nav.popUntil((r) => r.isFirst);
      say.showSnackBar(SnackBar(
          duration: const Duration(seconds: 8),
          content: Text(l.deleteScheduled(dates.formatMediumDate(at)))));
    } on PostgrestException catch (e) {
      _error = deletionProblem(l, e);
    } catch (_) {
      _error = l.errGeneric;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final a = ref.watch(accountProvider);
    if (a == null) return const Scaffold();
    final s = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(l.deleteAccount)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 32), children: [
              if (a.deleteAfter != null)
                const KeepAccountNote()
              else ...[
                SettingsGroup(children: [
                  SettingsRow(
                      icon: Icons.schedule, title: l.deleteStep1, sub: l.deleteStep1Sub),
                  SettingsRow(
                      icon: Icons.person_off_outlined, title: l.deleteStep2, sub: l.deleteStep2Sub),
                  SettingsRow(
                      icon: Icons.receipt_long_outlined,
                      title: l.deleteStep3,
                      sub: l.deleteStep3Sub),
                ]),
                Text(l.deleteTypeName(a.username)),
                const SizedBox(height: 10),
                TextField(
                  controller: _name,
                  autocorrect: false,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(labelText: l.username),
                ),
                const SizedBox(height: 16),
                if (_error != null)
                  SettingsNote(icon: Icons.error_outline, text: _error!, danger: true),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                      backgroundColor: s.error, foregroundColor: s.onError),
                  onPressed: _busy || _name.text.trim().toLowerCase() != a.username.toLowerCase()
                      ? null
                      : _delete,
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l.deleteConfirm),
                ),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}

/// Why the database said no, in the player's language.
String deletionProblem(L l, PostgrestException e) => switch (e.message) {
      final m when m.contains('withdraw your money') => l.deleteHasMoney,
      final m when m.contains('payment is still') => l.deletePending,
      final m when m.contains('cancel your tournaments') => l.deleteHosting,
      final m when m.contains('leave your tournaments') => l.deleteEntered,
      final m when m.contains('owner cannot') => l.deleteOwner,
      _ => e.code == 'PGRST202' ? l.deleteNotReady : l.errGeneric,
    };
