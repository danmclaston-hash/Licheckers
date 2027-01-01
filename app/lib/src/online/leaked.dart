import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

/// Is this password on the public list of stolen passwords
/// (haveibeenpwned.com)? Only the first 5 signs of its fingerprint leave the
/// phone: hundreds of passwords share them, so nobody learns the password.
///
/// Without an answer we say no: a slow network must not stop anybody.
Future<bool> isLeaked(String password, {http.Client? client}) async {
  final print = sha1.convert(utf8.encode(password)).toString().toUpperCase();
  final c = client ?? http.Client();
  try {
    final res = await c
        .get(Uri.https('api.pwnedpasswords.com', '/range/${print.substring(0, 5)}'))
        .timeout(const Duration(seconds: 4));
    final rest = '${print.substring(5)}:';
    return res.statusCode == 200 && const LineSplitter().convert(res.body).any((l) => l.startsWith(rest));
  } catch (_) {
    return false;
  } finally {
    if (client == null) c.close();
  }
}
