import 'dart:async';

import 'package:flutter/material.dart';
import 'package:licheckers_shared/licheckers_shared.dart' show paidWatchDelay;

import '../i18n.dart';
import 'balance.dart';
import 'sponsor_logo.dart';
import 'tournament_rules.dart';

/// Live countdown: to the start, then to the end.
/// (Uses this device's clock for now; the server's clock once online.)
class Countdown extends StatefulWidget {
  final DateTime start, end;
  final TextStyle? style;
  const Countdown({super.key, required this.start, required this.end, this.style});

  @override
  State<Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<Countdown> {
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final now = DateTime.now();
    final String text;
    if (now.isBefore(widget.start)) {
      text = l.startsIn(timeLeft(l, widget.start.difference(now)));
    } else if (now.isBefore(widget.end)) {
      text = l.liveEndsIn(timeLeft(l, widget.end.difference(now)));
    } else {
      text = l.finished;
    }
    return Text(text,
        style: (widget.style ?? const TextStyle())
            .copyWith(fontFeatures: const [FontFeature.tabularFigures()]));
  }
}

String clockName(L l, ClockType c) => switch (c) {
      ClockType.bullet => l.clock_bullet,
      ClockType.blitz => l.clock_blitz,
      ClockType.rapid => l.clock_rapid,
      ClockType.classic => l.clock_classic,
    };

/// "3+2 Blitz"
String clockText(L l, TournamentDraft d) =>
    '${clockLabel(d.baseMin, d.incSec)} ${clockName(l, d.clock)}';

String formatName(L l, TFormat f) => f == TFormat.arena ? l.arena : l.swiss;

String problemText(L l, Problem p, TournamentDraft d) => switch (p.code) {
      ProblemCode.nameShort => l.p_nameShort,
      ProblemCode.clockRange => l.p_clockRange(clockName(l, d.clock)),
      ProblemCode.lengthRange => l.p_lengthRange,
      ProblemCode.startSoon => l.p_startSoon,
      ProblemCode.sponsoredStartSoon => l.p_sponsoredStartSoon,
      ProblemCode.swissFew => l.p_swissFew(p.n),
      ProblemCode.swissTooMany => l.p_swissTooMany(p.n),
      ProblemCode.arenaTooSlow => l.p_arenaTooSlow,
      ProblemCode.minPlayers => l.p_minPlayers,
      ProblemCode.maxBelowMin => l.p_maxBelowMin,
      ProblemCode.poolTooSmall => l.p_poolTooSmall(ugx(p.n)),
      ProblemCode.prizesNeedPlayers => l.p_prizesNeedPlayers(p.n),
      ProblemCode.advert => l.adNotReady,
    };

String logoErrorText(L l, LogoError e) => switch (e.issue) {
      LogoIssue.svg => l.e_svg,
      LogoIssue.type => l.e_type,
      LogoIssue.big => l.e_big,
      LogoIssue.empty => l.e_empty,
      LogoIssue.https => l.e_https,
      LogoIssue.link => l.e_link,
      LogoIssue.http => l.e_http('${e.httpCode}'),
      LogoIssue.webpage => l.e_webpage,
      LogoIssue.notPicture => l.e_notPicture,
    };

String splitName(L l, String key) => switch (key) {
      'Winner takes all' => l.split_winner,
      'Top 3' => l.split_top3,
      'Top 5' => l.split_top5,
      _ => key,
    };

/// A small rounded tag.
class Tag extends StatelessWidget {
  final String text;
  final IconData? icon;
  final Color? colour;
  const Tag(this.text, {super.key, this.icon, this.colour});

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final c = colour ?? s.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: c.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[Icon(icon, size: 13, color: c), const SizedBox(width: 4)],
        Flexible(
          child: Text(text,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c)),
        ),
      ]),
    );
  }
}

/// A sponsor-coloured version of the app look, only for the tournament's own
/// screens. The board is drawn from its own theme, so it is never affected.
///
/// The strip shows the exact colour of the brand. Texts and buttons get a
/// shade of it that can be read: yellow on white cannot. [wall] is a picture
/// behind the page, when there is one.
ThemeData skinTheme(ThemeData base, Color seed, {Backdrop? wall}) {
  final dark = base.brightness == Brightness.dark;
  final old = base.colorScheme;
  final surface = mixed(old.surface, seed, dark ? .10 : .07);
  final card = mixed(old.surfaceContainer, seed, dark ? .16 : .05);
  final high = mixed(old.surfaceContainerHigh, seed, .2);
  final tint = mixed(card, seed, dark ? .22 : .35);
  final under = [surface, card, high, tint, if (wall != null) ...[wall.darkest, wall.lightest]];
  final primary = readableOn(seed, under, dark: dark);
  final muted = readableOn(old.onSurfaceVariant, under, dark: dark);
  final ink = contrastRatio(primary, Colors.white) >= contrastRatio(primary, Colors.black)
      ? Colors.white
      : Colors.black;
  final scheme = old.copyWith(
    primary: primary,
    onPrimary: ink,
    primaryContainer: tint,
    onPrimaryContainer: old.onSurface,
    secondaryContainer: high,
    onSecondaryContainer: old.onSurface,
    surface: surface,
    onSurfaceVariant: muted,
    outline: muted,
    outlineVariant: mixed(old.outlineVariant, seed, .25),
    surfaceContainerLowest: surface,
    surfaceContainerLow: card,
    surfaceContainer: card,
    surfaceContainerHigh: high,
    surfaceContainerHighest: high,
  );
  final page = wall == null ? surface : Colors.transparent;
  return base.copyWith(
    colorScheme: scheme,
    scaffoldBackgroundColor: page,
    appBarTheme: base.appBarTheme.copyWith(backgroundColor: page),
    cardTheme: base.cardTheme.copyWith(color: card),
    bottomSheetTheme: base.bottomSheetTheme.copyWith(backgroundColor: card),
    dialogTheme: base.dialogTheme.copyWith(backgroundColor: card),
  );
}

/// "Presented by ..." strip. Static, outside the board, never over it.
class SponsorStrip extends StatelessWidget {
  final String text;
  final Color colour;
  final ImageProvider? logo;
  const SponsorStrip(this.text, this.colour, {super.key, this.logo});

  @override
  Widget build(BuildContext context) {
    final ink = inkOn(colour);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
          color: colour, borderRadius: BorderRadius.circular(8)),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        if (logo != null) ...[
          Container(
            padding: const EdgeInsets.all(2),
            constraints: const BoxConstraints(maxWidth: 72),
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(4)),
            child: Image(
                image: ResizeImage(logo!, height: 104, policy: ResizeImagePolicy.fit),
                height: 26,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const SizedBox.shrink()),
          ),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(text,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: ink, fontWeight: FontWeight.w700, fontSize: 13)),
        ),
      ]),
    );
  }
}

/// How late people watch the games of a tournament (the server decides it).
String watchLine(L l, int fee) =>
    fee > 0 ? l.watchDelayed(paidWatchDelay.inSeconds) : l.watchNoDelay;
