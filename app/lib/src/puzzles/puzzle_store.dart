import 'dart:convert';

import 'package:checkers_engine/checkers_engine.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:licheckers_shared/licheckers_shared.dart';

import '../settings.dart';

/// The puzzles of each variant, loaded once from the app's files.
final puzzlesProvider =
    FutureProvider.family<List<Puzzle>, String>((ref, variant) async {
  try {
    final text = await rootBundle.loadString('assets/puzzles/$variant.json');
    return Puzzle.listFromJson(text);
  } catch (_) {
    return const []; // no puzzles for this variant yet
  }
});

/// Your puzzle progress, kept on this device (and in the account).
class PuzzleProgress {
  /// Puzzle rating (Glicko-2, like games): it goes up when you solve
  /// puzzles harder than your level.
  final Rating rating;
  final Set<String> solved, failed;
  final int streak, bestStreak;

  /// Day ("2026-12-03") of the last solved daily puzzle.
  final String? dailyDone;
  const PuzzleProgress({
    this.rating = const Rating(),
    this.solved = const {},
    this.failed = const {},
    this.streak = 0,
    this.bestStreak = 0,
    this.dailyDone,
  });

  Map<String, Object?> toJson() => {
        'rating': rating.toJson(),
        'solved': solved.toList(),
        'failed': failed.toList(),
        'streak': streak,
        'best': bestStreak,
        'daily': dailyDone,
      };

  /// Progress made on two devices, put together. The rating and the streak
  /// come from the one with more puzzles tried: they cannot be added up.
  PuzzleProgress merge(PuzzleProgress o) {
    int tried(PuzzleProgress p) => {...p.solved, ...p.failed}.length;
    final main = tried(o) > tried(this) ? o : this;
    final days = [?dailyDone, ?o.dailyDone]..sort();
    return PuzzleProgress(
      rating: main.rating,
      solved: {...solved, ...o.solved},
      failed: {...failed, ...o.failed},
      streak: main.streak,
      bestStreak: bestStreak > o.bestStreak ? bestStreak : o.bestStreak,
      dailyDone: days.lastOrNull,
    );
  }

  /// Saved progress, or a fresh start when there is none or it is damaged.
  static PuzzleProgress read(Object? saved) {
    try {
      return PuzzleProgress.fromJson(saved as Map<String, dynamic>);
    } catch (_) {
      return const PuzzleProgress();
    }
  }

  factory PuzzleProgress.fromJson(Map<String, dynamic> j) => PuzzleProgress(
        rating: Rating.fromJson(j['rating'] as Map<String, dynamic>),
        solved: {for (final s in j['solved'] as List) s as String},
        failed: {for (final s in j['failed'] as List) s as String},
        streak: j['streak'] as int,
        bestStreak: j['best'] as int,
        dailyDone: j['daily'] as String?,
      );
}

String dayKey(DateTime t) =>
    '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';

/// The daily puzzle: the same one for everyone on the same day.
Puzzle? dailyPuzzle(List<Puzzle> all, DateTime today) {
  if (all.isEmpty) return null;
  final days = DateTime.utc(today.year, today.month, today.day)
          .difference(DateTime.utc(2026))
          .inDays;
  // Step through the list with a big prime so neighbouring days differ.
  return all[(days * 7919) % all.length];
}

/// The next puzzle to practise: unsolved, closest to your rating.
Puzzle? nextPuzzle(List<Puzzle> all, PuzzleProgress p, {String? skip}) {
  final open = [
    for (final z in all)
      if (!p.solved.contains(z.id) && z.id != skip) z
  ];
  final pool = open.isEmpty ? [for (final z in all) if (z.id != skip) z] : open;
  if (pool.isEmpty) return all.firstOrNull;
  pool.sort((a, b) => (a.rating - p.rating.rating).abs().compareTo(
      (b.rating - p.rating.rating).abs()));
  return pool.first;
}

class PuzzleStore extends Notifier<PuzzleProgress> {
  static const _key = 'puzzles.v1';

  @override
  PuzzleProgress build() {
    final raw = ref.read(prefsProvider).getString(_key);
    return PuzzleProgress.read(raw == null ? null : jsonDecode(raw));
  }

  /// Record an attempt. Only the first try of a puzzle changes the rating,
  /// so trying again until it works cannot farm points.
  /// Returns the rating change.
  int record(Puzzle z, {required bool solved, bool daily = false}) {
    final p = state;
    final firstTry = !p.solved.contains(z.id) && !p.failed.contains(z.id);
    var rating = p.rating;
    if (firstTry) {
      rating = updateRating(p.rating, [
        RatedResult(Rating(rating: z.rating.toDouble(), deviation: 80),
            solved ? 1 : 0)
      ]);
    }
    final streak = solved ? p.streak + 1 : 0;
    replace(PuzzleProgress(
      rating: rating,
      solved: solved ? {...p.solved, z.id} : p.solved,
      failed: !solved && firstTry ? {...p.failed, z.id} : p.failed,
      streak: streak,
      bestStreak: streak > p.bestStreak ? streak : p.bestStreak,
      dailyDone: daily && solved ? dayKey(DateTime.now()) : p.dailyDone,
    ));
    return rating.shown - p.rating.shown;
  }

  void replace(PuzzleProgress p) {
    state = p;
    ref.read(prefsProvider).setString(_key, jsonEncode(p.toJson()));
  }
}

final puzzleProgressProvider =
    NotifierProvider<PuzzleStore, PuzzleProgress>(PuzzleStore.new);
