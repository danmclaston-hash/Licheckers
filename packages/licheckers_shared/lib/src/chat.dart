/// Chat rules shared by the app and the server.
///
/// Quick messages ([presets]) are sent as an id, so each player reads them
/// in their own language. Typed messages are cleaned by [cleanChat] on the
/// server (the app also runs it, so you see what the other player sees).
library;

const presets = [
  'hello', 'goodLuck', 'haveFun', 'thanks', 'wellPlayed', 'oops',
  'goodGame', 'rematch',
];

const maxChatLength = 140;

/// Words replaced by stars. Kept short on purpose: blocking is done by
/// muting and reporting; this only stops the most common insults.
/// (English, Swahili, Luganda, French; extend as reports come in.)
const _blocked = [
  'fuck', 'shit', 'bitch', 'cunt', 'nigger', 'nigga', 'whore', 'slut',
  'dick', 'pussy', 'bastard', 'asshole', 'porn', 'sex',
  'malaya', 'msenge', 'shoga',
  'kifulu', 'nkuba',
  'merde', 'putain', 'salope', 'connard', 'pute',
];

final _blockedRe = RegExp(
  r'\b(' + _blocked.map(RegExp.escape).join('|') + r')\w*',
  caseSensitive: false,
);

/// Links and phone numbers are removed: they are how scams and spam start.
final _linkRe = RegExp(
    r'(https?://\S+|www\.\S+|\b\S+\.(com|net|org|ug|ke|tz|io|app|me)\b\S*)',
    caseSensitive: false);
final _phoneRe = RegExp(r'(\+?\d[\d\s-]{7,}\d)');

/// The text that will be shown, or null if nothing is left to send.
String? cleanChat(String text) {
  var t = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (t.isEmpty) return null;
  if (t.length > maxChatLength) t = t.substring(0, maxChatLength);
  t = t.replaceAllMapped(_blockedRe, (m) => '*' * m.group(0)!.length);
  t = t.replaceAll(_linkRe, '[link]');
  t = t.replaceAll(_phoneRe, '[number]');
  return t.trim().isEmpty ? null : t;
}

/// At most [perWindow] messages every [window]; then the player waits.
class ChatLimiter {
  final int perWindow;
  final Duration window;
  final _sent = <DateTime>[];
  ChatLimiter({this.perWindow = 5, this.window = const Duration(seconds: 10)});

  bool allow([DateTime? now]) {
    final t = now ?? DateTime.now();
    _sent.removeWhere((s) => t.difference(s) > window);
    if (_sent.length >= perWindow) return false;
    _sent.add(t);
    return true;
  }
}
