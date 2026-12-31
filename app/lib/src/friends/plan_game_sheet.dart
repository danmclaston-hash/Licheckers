import 'package:checkers_core/checkers_core.dart';
import 'package:flutter/material.dart';
import 'package:licheckers_shared/licheckers_shared.dart';

import '../i18n.dart';
import '../online/online_screens.dart' show OnlineSection;
import 'friends_screen.dart' show dayAndTime;

typedef GameWish = ({String variant, Pool pool, bool rated, DateTime? at});

/// What to play with a friend, and when. Returns null when closed.
Future<GameWish?> showPlanGame(BuildContext context, String friend,
        {required bool now, required String variant}) =>
    showModalBottomSheet<GameWish>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (_) => _PlanGame(friend: friend, now: now, variant: variant),
    );

/// The time the sheet starts with: the next full hour that is at least ten
/// minutes away (the database wants five, and choosing takes a moment).
DateTime proposedTime(DateTime now) {
  final n = now.add(const Duration(minutes: 10));
  return DateTime(n.year, n.month, n.day, n.hour + 1);
}

class _PlanGame extends StatefulWidget {
  final String friend, variant;
  final bool now;
  const _PlanGame({required this.friend, required this.now, required this.variant});

  @override
  State<_PlanGame> createState() => _PlanGameState();
}

class _PlanGameState extends State<_PlanGame> {
  late String _variant = widget.variant;
  Pool _pool = const Pool(5, 3);
  bool _rated = true;
  late DateTime _at = proposedTime(DateTime.now());

  bool get _timeOk {
    final now = DateTime.now();
    return _at.isAfter(now.add(const Duration(minutes: 5))) &&
        _at.isBefore(now.add(const Duration(days: 60)));
  }

  Future<void> _pick() async {
    final now = DateTime.now();
    final day = await showDatePicker(
        context: context,
        initialDate: _at,
        firstDate: now,
        lastDate: now.add(const Duration(days: 59)));
    if (day == null || !mounted) return;
    final time =
        await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_at));
    if (time == null || !mounted) return;
    setState(() => _at = DateTime(day.year, day.month, day.day, time.hour, time.minute));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = Theme.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(widget.now ? l.playNow : l.planGame, style: t.textTheme.titleLarge),
        Text(l.gameWith(widget.friend)),
        const SizedBox(height: 16),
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
        const SizedBox(height: 16),
        Text(l.clockLabel, style: t.textTheme.labelLarge),
        const SizedBox(height: 6),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final p in OnlineSection.pools)
            ChoiceChip(
                label: Text(p.id),
                selected: _pool == p,
                onSelected: (_) => setState(() => _pool = p)),
        ]),
        SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.ratedGame),
            value: _rated,
            onChanged: (v) => setState(() => _rated = v)),
        if (!widget.now) ...[
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event_outlined),
            title: Text(dayAndTime(context, _at)),
            subtitle: Text(_timeOk ? l.localTime(widget.friend) : l.errTimeWindow,
                style: _timeOk ? null : TextStyle(color: t.colorScheme.error)),
            trailing: TextButton(onPressed: _pick, child: Text(l.dayAndTime)),
          ),
          const SizedBox(height: 8),
        ],
        FilledButton(
          onPressed: widget.now || _timeOk
              ? () => Navigator.pop<GameWish>(context, (
                    variant: _variant,
                    pool: _pool,
                    rated: _rated,
                    at: widget.now ? null : _at,
                  ))
              : null,
          child: Text(l.send),
        ),
      ]),
    );
  }
}
