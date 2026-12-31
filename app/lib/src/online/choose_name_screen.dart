import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../i18n.dart';
import 'account.dart';

/// Choose the public name: at the first sign-in (shown instead of the app
/// until it is done), or later to change it. The name is checked while
/// typing, and the database makes sure no two players ever share one.
class ChooseNameScreen extends ConsumerStatefulWidget {
  /// Changing a name that was chosen before.
  final bool change;
  const ChooseNameScreen({super.key, this.change = false});

  @override
  ConsumerState<ChooseNameScreen> createState() => _ChooseNameScreenState();
}

class _ChooseNameScreenState extends ConsumerState<ChooseNameScreen> {
  final _name = TextEditingController();
  Timer? _wait;
  bool _busy = false, _free = false;
  String? _problem;

  @override
  void dispose() {
    _wait?.cancel();
    _name.dispose();
    super.dispose();
  }

  void _typed(String text) {
    _wait?.cancel();
    setState(() {
      _free = false;
      _problem = null;
    });
    if (!validUsername(text)) return;
    _wait = Timer(const Duration(milliseconds: 400), () async {
      String? why;
      try {
        why = await ref.read(accountProvider.notifier).nameProblem(text);
      } catch (_) {
        return; // offline: saving will say so
      }
      if (!mounted || _name.text != text) return;
      setState(() {
        _free = why == null;
        _problem = why == null ? null : nameProblemText(context.l, why);
      });
    });
  }

  Future<void> _save() async {
    final l = context.l;
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await ref.read(accountProvider.notifier).rename(_name.text);
      if (mounted && widget.change) Navigator.pop(context);
    } catch (e) {
      if (mounted) setState(() => _problem = nameProblemText(l, '$e'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = Theme.of(context);
    final ok = validUsername(_name.text);
    return Scaffold(
      appBar: AppBar(title: widget.change ? Text(l.changeUsername) : null),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 32), children: [
              if (!widget.change) ...[
                const Center(
                  child: Image(
                      image: AssetImage('assets/logo/logo.webp'), width: 120, height: 120),
                ),
                Text(l.chooseName,
                    textAlign: TextAlign.center, style: t.textTheme.headlineSmall),
                const SizedBox(height: 6),
              ],
              Text(widget.change ? l.nameWait : l.chooseNameWhy,
                  textAlign: TextAlign.center,
                  style: t.textTheme.bodyMedium
                      ?.copyWith(color: t.colorScheme.onSurfaceVariant)),
              const SizedBox(height: 20),
              TextField(
                controller: _name,
                autofocus: true,
                autocorrect: false,
                enableSuggestions: false,
                maxLength: 20,
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9_]'))],
                onChanged: _typed,
                onSubmitted: (_) => ok && !_busy ? _save() : null,
                decoration: InputDecoration(
                  labelText: l.username,
                  helperText: _free ? l.nameFree : l.usernameRule,
                  errorText: _problem,
                  errorMaxLines: 2,
                  suffixIcon: _free
                      ? Icon(Icons.check_circle, color: t.colorScheme.primary)
                      : null,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: ok && !_busy && _problem == null ? _save : null,
                child: Text(widget.change ? l.save : l.continueText),
              ),
              if (!widget.change)
                TextButton(
                  onPressed: () => ref.read(accountProvider.notifier).signOut(),
                  child: Text(l.signOut),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// The database's answer about a name, in the player's language.
String nameProblemText(L l, String why) => switch (why) {
      final w when w.contains('name taken') => l.usernameTaken,
      final w when w.contains('name reserved') => l.nameReserved,
      final w when w.contains('name rule') => l.usernameRule,
      final w when w.contains('every 30 days') => l.nameWait,
      _ => l.errGeneric,
    };
