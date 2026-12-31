// Run after `flutter build web`: tells the service worker (web/sw.js) which
// files make up this release. Run from app/:  dart run tool/offline.dart
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

void main() {
  final root = Directory('build/web');
  final sw = File('${root.path}/sw.js');
  // Not part of the running app: maps for debugging, the workers, and the
  // privacy policy (always read fresh).
  final skip = RegExp(r'\.(map|deps|symbols)$|^\.|^sw\.js$|^flutter_service_worker\.js$|^privacy\.html$');
  final files = <String, String>{};
  for (final f in root.listSync(recursive: true).whereType<File>()) {
    final path = f.path.substring(root.path.length + 1).replaceAll(r'\', '/');
    if (skip.hasMatch(path)) continue;
    files[path] = sha256.convert(f.readAsBytesSync()).toString().substring(0, 12);
  }
  final sorted = {for (final k in files.keys.toList()..sort()) k: files[k]};
  const empty = 'const FILES = {};';
  final code = sw.readAsStringSync();
  if (!code.contains(empty)) {
    stderr.writeln('sw.js has no "$empty": build the web app first.');
    exit(1);
  }
  sw.writeAsStringSync(code.replaceFirst(empty, 'const FILES = ${jsonEncode(sorted)};'));
  stdout.writeln('Offline: ${sorted.length} files listed.');
}
