import 'package:checkers_core/checkers_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../i18n.dart';
import '../settings.dart';

/// The game you play and learn; tap to pick another. The choice stays until
/// you change it, on every page and on every device of your account.
class VariantPill extends ConsumerWidget {
  final VariantRules rules;
  const VariantPill(this.rules, {super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final t = Theme.of(context);
    return Material(
      color: t.colorScheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: t.colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showModalBottomSheet<void>(
          context: context,
          showDragHandle: true,
          isScrollControlled: true,
          builder: (sheet) => SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * .8),
              child: ListView(shrinkWrap: true, children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Text(l.chooseVariant, style: t.textTheme.titleMedium),
                ),
                for (final v in Variants.all)
                  ListTile(
                    title: Text(variantName(l, v.id),
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(tagline(l, v)),
                    trailing: v.id == rules.id
                        ? Icon(Icons.check, color: t.colorScheme.primary)
                        : null,
                    onTap: () {
                      ref
                          .read(settingsProvider.notifier)
                          .change((x) => x.copyWith(variant: v.id));
                      Navigator.pop(sheet);
                    },
                  ),
              ]),
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(children: [
            Icon(Icons.grid_on, color: t.colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(variantName(l, rules.id),
                    style: t.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                Text(tagline(l, rules),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.textTheme.bodySmall
                        ?.copyWith(color: t.colorScheme.onSurfaceVariant)),
              ]),
            ),
            const Icon(Icons.expand_more),
          ]),
        ),
      ),
    );
  }
}
