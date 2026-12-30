import 'package:flutter/material.dart';

import '../theme.dart';

// The building blocks of every settings page, so account, privacy and look
// pages all read the same way.

/// A card of rows with thin lines between them, and a small heading above.
class SettingsGroup extends StatelessWidget {
  final String? title;
  final List<Widget> children;
  const SettingsGroup({super.key, this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (title != null)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(4, 0, 4, 8),
            child: Text(title!,
                style: t.textTheme.labelLarge?.copyWith(color: t.colorScheme.onSurfaceVariant)),
          ),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(children: [
            for (final (i, c) in children.indexed) ...[
              if (i > 0) const Divider(height: 1),
              c,
            ],
          ]),
        ),
      ]),
    );
  }
}

/// One row: an icon, a title, a line under it. Opens something.
class SettingsRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? sub;
  final VoidCallback? onTap;
  final bool selected, danger;
  final Widget? trailing;
  const SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    this.sub,
    this.onTap,
    this.selected = false,
    this.danger = false,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final ink = danger ? s.error : s.primary;
    return ListTile(
      shape: const RoundedRectangleBorder(),
      selected: selected,
      selectedTileColor: s.primaryContainer,
      selectedColor: s.onSurface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
            color: ink.withValues(alpha: .14), borderRadius: BorderRadius.circular(11)),
        child: Icon(icon, size: 21, color: ink),
      ),
      title: Text(title,
          style: TextStyle(fontWeight: FontWeight.w700, color: danger ? s.error : null)),
      subtitle: sub == null
          ? null
          : Text(sub!, maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: trailing ?? (onTap == null ? null : const Icon(Icons.chevron_right)),
      onTap: onTap,
    );
  }
}

/// One on/off row.
class SettingsSwitch extends StatelessWidget {
  final String title;
  final String? sub;
  final bool value;
  final ValueChanged<bool> onChanged;
  const SettingsSwitch(
      {super.key, required this.title, this.sub, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) => SwitchListTile(
        shape: const RoundedRectangleBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: sub == null ? null : Text(sub!),
        value: value,
        onChanged: onChanged,
      );
}

/// Free content inside a group (a picker, a preview), with a label above.
class SettingsBlock extends StatelessWidget {
  final String? label;
  final Widget child;
  const SettingsBlock({super.key, this.label, required this.child});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: double.infinity,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (label != null) ...[
              Text(label!, style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
            ],
            child,
          ]),
        ),
      );
}

/// A tinted note with an icon.
class SettingsNote extends StatelessWidget {
  final IconData icon;
  final String text;
  final Widget? action;
  final bool danger;
  const SettingsNote(
      {super.key, required this.icon, required this.text, this.action, this.danger = false});

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final ink = danger ? s.error : s.primary;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ink.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(kRadius),
        border: Border.all(color: ink.withValues(alpha: .35)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 20, color: ink),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ]),
        if (action != null)
          Align(alignment: AlignmentDirectional.centerEnd, child: action),
      ]),
    );
  }
}
