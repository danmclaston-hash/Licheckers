import 'package:licheckers_shared/licheckers_shared.dart';

import 'auth.dart';

/// "Play with me": a link one player makes and another one opens. It is a
/// waiting room for two. Leaving the page or closing the app does not end it;
/// the game starts when both are in it at the same moment.
class Invite {
  /// How long a link can be used.
  static const lives = Duration(hours: 24);

  /// Open links per player; a new one after that replaces the oldest.
  static const perPlayer = 5;

  final String code;
  final Identity by;
  final String variant;
  final int base, inc;
  final bool rated;

  /// The colour of the one who made it: 'white', 'black' or 'random'.
  final String colour;
  final DateTime created;

  /// The player who opened the link.
  Identity? guest;

  /// Who is in the waiting room right now (always connected players).
  final here = <String>{};

  /// When each of them was last sent a notification.
  final told = <String, DateTime>{};

  Invite(this.code, this.by, this.variant, this.base, this.inc, this.rated, this.colour,
      this.created);

  bool isFor(String userId) => userId == by.id || userId == guest?.id;
  Identity? otherThan(String userId) => userId == by.id ? guest : by;
  bool get ready => guest != null && here.contains(by.id) && here.contains(guest!.id);
  bool over(DateTime now) => now.difference(created) > lives;

  /// What [userId] is told about it.
  Map<String, Object?> stateFor(String userId) {
    final other = otherThan(userId);
    return {
      't': Msg.inviteState,
      'code': code,
      'variant': variant,
      'base': base,
      'inc': inc,
      'mine': userId == by.id,
      'other': ?other?.name,
      'otherHere': other != null && here.contains(other.id),
    };
  }

  static List<Object?> _who(Identity i) => [i.id, i.name, i.guest];
  static Identity _read(dynamic j) {
    final l = j as List;
    return Identity(l[0] as String, l[1] as String, guest: l[2] == true);
  }

  Map<String, Object?> save() => {
        'code': code,
        'by': _who(by),
        if (guest case final g?) 'guest': _who(g),
        'variant': variant,
        'base': base,
        'inc': inc,
        'rated': rated,
        'colour': colour,
        'at': created.millisecondsSinceEpoch,
      };

  factory Invite.restore(Map<String, dynamic> m) => Invite(
        m['code'] as String,
        _read(m['by']),
        m['variant'] as String,
        m['base'] as int,
        m['inc'] as int,
        m['rated'] == true,
        m['colour'] as String,
        DateTime.fromMillisecondsSinceEpoch((m['at'] as num).toInt()),
      )..guest = m['guest'] == null ? null : _read(m['guest']);
}
