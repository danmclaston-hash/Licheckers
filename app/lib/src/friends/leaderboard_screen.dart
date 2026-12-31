import 'package:checkers_core/checkers_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:licheckers_shared/licheckers_shared.dart';

import '../avatar.dart';
import '../i18n.dart';
import '../online/account.dart';
import 'friends_api.dart';
import 'player_screen.dart';

/// The best players of one variant and speed. No two share a place.
class LeaderboardScreen extends ConsumerStatefulWidget {
  final String variant;
  const LeaderboardScreen({super.key, required this.variant});

  @override
  ConsumerState<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends ConsumerState<LeaderboardScreen> {
  late String _variant = widget.variant;
  String _speed = 'blitz';

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = Theme.of(context);
    final perf = ratingKey(_variant, _speed);
    final me = ref.watch(accountProvider)?.id;
    return Scaffold(
      appBar: AppBar(title: Text(l.leaderboard)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: RefreshIndicator(
            onRefresh: () => ref.refresh(leadersProvider(perf).future),
            child: ListView(padding: const EdgeInsets.all(16), children: [
              DropdownMenu<String>(
                initialSelection: _variant,
                expandedInsets: EdgeInsets.zero,
                requestFocusOnTap: false,
                onSelected: (v) => setState(() => _variant = v ?? _variant),
                dropdownMenuEntries: [
                  for (final v in Variants.all)
                    DropdownMenuEntry(value: v.id, label: variantName(l, v.id)),
                ],
              ),
              const SizedBox(height: 12),
              SegmentedButton<String>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: 'bullet', label: Text(l.clock_bullet)),
                  ButtonSegment(value: 'blitz', label: Text(l.clock_blitz)),
                  ButtonSegment(value: 'rapid', label: Text(l.clock_rapid)),
                  ButtonSegment(value: 'classic', label: Text(l.clock_classic)),
                ],
                selected: {_speed},
                onSelectionChanged: (s) => setState(() => _speed = s.first),
              ),
              const SizedBox(height: 12),
              ...ref.watch(leadersProvider(perf)).when(
                    loading: () => const [LinearProgressIndicator()],
                    error: (_, _) => [Text(l.errGeneric)],
                    data: (list) => list.isEmpty
                        ? [
                            Padding(
                                padding: const EdgeInsets.symmetric(vertical: 32),
                                child: Text(l.noLeaders, textAlign: TextAlign.center)),
                          ]
                        : [
                            for (final p in list)
                              ListTile(
                                selected: p.id == me,
                                leading: Row(mainAxisSize: MainAxisSize.min, children: [
                                  SizedBox(
                                    width: 32,
                                    child: Text('${p.place}',
                                        textAlign: TextAlign.end,
                                        style: t.textTheme.titleMedium?.copyWith(
                                            color:
                                                p.place <= 3 ? t.colorScheme.secondary : null)),
                                  ),
                                  const SizedBox(width: 12),
                                  Avatar(p.name, path: p.avatar, radius: 18),
                                ]),
                                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                                    builder: (_) => PlayerScreen(id: p.id))),
                                title: Text(p.name),
                                subtitle: Text(l.gamesPlayed(p.games)),
                                trailing: Text('${p.rating}', style: t.textTheme.titleMedium),
                              ),
                          ],
                  ),
            ]),
          ),
        ),
      ),
    );
  }
}
