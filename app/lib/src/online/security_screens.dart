import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;

import '../i18n.dart';
import '../settings_pages/parts.dart';
import 'account.dart';
import 'leaked.dart';
import 'online_tournaments.dart' show LoadFailed;
import 'prove.dart';

/// One small form: some fields, a note about what went wrong, one button.
class _Form extends StatelessWidget {
  final String title;
  final String? intro, error, done;
  final List<Widget> fields;
  final String action;
  final VoidCallback? onAction;
  final Widget? below;
  final bool back;
  const _Form({
    required this.title,
    this.intro,
    this.error,
    this.done,
    required this.fields,
    required this.action,
    required this.onAction,
    this.below,
    this.back = true,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title), automaticallyImplyLeading: back),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: AutofillGroup(
                child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 32), children: [
                  if (intro != null) ...[Text(intro!), const SizedBox(height: 16)],
                  for (final f in fields) ...[f, const SizedBox(height: 12)],
                  if (error != null)
                    SettingsNote(icon: Icons.error_outline, text: error!, danger: true),
                  if (done != null)
                    SettingsNote(icon: Icons.mark_email_read_outlined, text: done!),
                  FilledButton(onPressed: onAction, child: Text(action)),
                  ?below,
                ]),
              ),
            ),
          ),
        ),
      );
}

/// A password field with an eye to look at it.
class PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? helper;
  final bool isNew;
  final VoidCallback? onSubmitted;
  const PasswordField(
      {super.key,
      required this.controller,
      required this.label,
      this.helper,
      this.isNew = false,
      this.onSubmitted});

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _show = false;

  @override
  Widget build(BuildContext context) => TextField(
        controller: widget.controller,
        obscureText: !_show,
        autofillHints: [widget.isNew ? AutofillHints.newPassword : AutofillHints.password],
        onSubmitted: (_) => widget.onSubmitted?.call(),
        decoration: InputDecoration(
          labelText: widget.label,
          helperText: widget.helper,
          prefixIcon: const Icon(Icons.lock_outline),
          suffixIcon: IconButton(
            tooltip: context.l.showPassword,
            icon: Icon(_show ? Icons.visibility_off_outlined : Icons.visibility_outlined),
            onPressed: () => setState(() => _show = !_show),
          ),
        ),
      );
}

/// Change my password, or choose the first one. With [fromEmail] the player
/// came by the link in the "forgot password" email and does not know the old
/// one.
class ChangePasswordScreen extends ConsumerStatefulWidget {
  final bool fromEmail;
  const ChangePasswordScreen({super.key, this.fromEmail = false});

  @override
  ConsumerState<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _current = TextEditingController(), _next = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    super.dispose();
  }

  void _close() => widget.fromEmail
      ? ref.read(newPasswordProvider.notifier).state = false
      : Navigator.of(context).pop();

  /// [asks]: the account has a password, so the old one is needed.
  Future<void> _save({required bool asks, required bool fresh}) async {
    final l = context.l;
    final say = ScaffoldMessenger.of(context);
    if (_next.text.length < 8) return setState(() => _error = l.passwordRule);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (await ref.read(leakCheckProvider)(_next.text)) {
        _error = l.leakedPassword;
        return;
      }
      // The first password of a Google account: Google says who it is.
      if (!asks && !fresh && (!mounted || !await proveItsMe(context, ref))) return;
      await ref.read(accountProvider.notifier).changePassword(asks ? _current.text : null, _next.text);
      say.showSnackBar(SnackBar(content: Text(l.passwordChanged)));
      if (mounted) _close();
    } on WrongPassword {
      _error = l.wrongPassword;
    } on AuthException catch (e) {
      _error = e.code == 'same_password' ? l.samePassword : l.errGeneric;
    } catch (_) {
      _error = l.errGeneric;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    if (widget.fromEmail) return _form(asks: false, fresh: true);
    return ref.watch(mySecurityProvider).when(
          skipLoadingOnReload: true,
          data: (s) => _form(asks: s.password, fresh: s.fresh),
          loading: () => Scaffold(
              appBar: AppBar(title: Text(l.password)),
              body: const Center(child: CircularProgressIndicator())),
          // Never guess: without an answer there is no form.
          error: (_, _) => Scaffold(
              appBar: AppBar(title: Text(l.password)),
              body: LoadFailed(text: l.errGeneric, again: () => ref.invalidate(mySecurityProvider))),
        );
  }

  Widget _form({required bool asks, required bool fresh}) {
    final l = context.l;
    final save = _busy ? null : () => _save(asks: asks, fresh: fresh);
    return _Form(
      title: asks ? l.changePassword : l.setPassword,
      intro: widget.fromEmail ? l.newPasswordWhy : null,
      back: !widget.fromEmail,
      error: _error,
      fields: [
        if (asks) PasswordField(controller: _current, label: l.currentPassword),
        PasswordField(
            controller: _next,
            label: l.newPassword,
            helper: l.passwordRule,
            isNew: true,
            onSubmitted: save),
      ],
      action: l.save,
      onAction: save,
      below: widget.fromEmail ? TextButton(onPressed: _close, child: Text(l.notNow)) : null,
    );
  }
}

final leakCheckProvider = Provider<Future<bool> Function(String)>((_) => isLeaked);

/// Every device that is signed in, and what changed lately.
class DevicesScreen extends ConsumerWidget {
  const DevicesScreen({super.key});

  Future<void> _do(BuildContext context, WidgetRef ref, Future<void> Function(AccountNotifier) f,
      [String? done]) async {
    final l = context.l, say = ScaffoldMessenger.of(context);
    try {
      await f(ref.read(accountProvider.notifier));
      if (done != null) say.showSnackBar(SnackBar(content: Text(done)));
    } catch (_) {
      say.showSnackBar(SnackBar(content: Text(l.errGeneric)));
    }
    ref.invalidate(mySecurityProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.devices)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ref.watch(mySecurityProvider).when(
                skipLoadingOnRefresh: true,
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => LoadFailed(
                    text: l.errGeneric, again: () => ref.invalidate(mySecurityProvider)),
                data: (s) => ListView(padding: const EdgeInsets.all(16), children: [
                  SettingsGroup(children: [
                    for (final d in s.devices)
                      SettingsRow(
                        icon: d.isPhone ? Icons.smartphone : Icons.computer,
                        title: d.isApp ? l.deviceApp : d.browser ?? l.deviceUnknown,
                        sub: d.here ? l.deviceHere : l.deviceSeen(dayTime(context, d.seen)),
                        trailing: d.here
                            ? Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary)
                            : TextButton(
                                onPressed: () =>
                                    _do(context, ref, (a) => a.signOutDevice(d.id)),
                                child: Text(l.signOut)),
                      ),
                  ]),
                  if (s.devices.length > 1) ...[
                    OutlinedButton.icon(
                        onPressed: () => _do(context, ref, (a) => a.signOutOthers(), l.othersOut),
                        icon: const Icon(Icons.phonelink_erase_outlined),
                        label: Text(l.signOutOthers)),
                    const SizedBox(height: 20),
                  ],
                  if (s.events.isNotEmpty) ...[
                    SettingsGroup(title: l.eventsTitle, children: [
                      for (final e in s.events)
                        SettingsRow(
                          icon: e.kind == 'password_changed' ? Icons.lock_outline : Icons.payments_outlined,
                          title: e.kind == 'password_changed' ? l.eventPassword : l.eventPayout,
                          sub: dayTime(context, e.at),
                        ),
                    ]),
                    Text(l.eventsWhy),
                  ],
                ]),
              ),
        ),
      ),
    );
  }
}

/// A new email address. It counts only after the link in an email.
class ChangeEmailScreen extends ConsumerStatefulWidget {
  const ChangeEmailScreen({super.key});

  @override
  ConsumerState<ChangeEmailScreen> createState() => _ChangeEmailScreenState();
}

class _ChangeEmailScreenState extends ConsumerState<ChangeEmailScreen> {
  final _email = TextEditingController(), _password = TextEditingController();
  bool _busy = false;
  String? _error, _done;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = context.l;
    final email = _email.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return setState(() => _error = l.typeEmailFirst);
    }
    setState(() {
      _busy = true;
      _error = _done = null;
    });
    try {
      final now = await ref.read(accountProvider.notifier).changeEmail(_password.text, email);
      _done = now ? l.emailChanged(email) : l.emailSent(email);
    } on WrongPassword {
      _error = l.wrongPassword;
    } on AuthException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = l.errGeneric;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return _Form(
      title: l.changeEmail,
      error: _error,
      done: _done,
      fields: [
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          decoration: InputDecoration(
              labelText: l.newEmail, prefixIcon: const Icon(Icons.mail_outline)),
        ),
        PasswordField(
            controller: _password,
            label: l.currentPassword,
            onSubmitted: _busy ? null : _save),
      ],
      action: l.save,
      onAction: _busy || _done != null ? null : _save,
    );
  }
}
