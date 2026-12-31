import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../i18n.dart';
import '../settings_pages/parts.dart';
import 'push.dart';

/// Notifications on this device: a switch, or why they are not possible.
/// Nothing at all where the device has none.
class NotifyRow extends ConsumerWidget {
  const NotifyRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final say = ScaffoldMessenger.of(context);
    final state = ref.watch(pushProvider).valueOrNull;
    return switch (state) {
      PushState.off || PushState.on => SettingsGroup(children: [
          SettingsSwitch(
            title: l.notifyOn,
            sub: l.notifySub,
            value: state == PushState.on,
            onChanged: (on) async {
              final push = ref.read(pushProvider.notifier);
              try {
                await (on ? push.enable() : push.disable());
              } catch (_) {
                say.showSnackBar(SnackBar(content: Text(l.errGeneric)));
              }
            },
          ),
        ]),
      PushState.blocked => SettingsNote(icon: Icons.notifications_off_outlined, text: l.notifyBlocked),
      PushState.needsInstall => SettingsNote(icon: Icons.ios_share, text: l.notifyInstall),
      PushState.unsupported || null => const SizedBox.shrink(),
    };
  }
}
