// Makes the puzzle files the app ships with:
//   dart run bin/make_puzzles.dart <variant|all> [count] [outDir]
// Example: dart run bin/make_puzzles.dart english 60 ../../app/assets/puzzles
import 'dart:convert';
import 'dart:io';

import 'package:checkers_core/checkers_core.dart';
import 'package:checkers_engine/checkers_engine.dart';

void main(List<String> args) {
  final which = args.isEmpty ? 'all' : args[0];
  final count = args.length > 1 ? int.parse(args[1]) : 60;
  final dir = args.length > 2 ? args[2] : '../../app/assets/puzzles';
  Directory(dir).createSync(recursive: true);
  for (final v in Variants.all) {
    if (which != 'all' && which != v.id) continue;
    final sw = Stopwatch()..start();
    final list = generatePuzzles(v, count,
        seed: v.id.hashCode & 0xffff,
        onFound: (p) => stdout.write('.'));
    list.sort((a, b) => a.rating - b.rating);
    File('$dir/${v.id}.json').writeAsStringSync(
        jsonEncode([for (final p in list) p.toJson()]));
    stdout.writeln(
        '\n${v.id}: ${list.length} puzzles in ${sw.elapsed.inSeconds}s');
  }
}
