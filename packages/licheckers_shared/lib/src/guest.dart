import 'dart:convert';

import 'package:crypto/crypto.dart';

/// The number others may see of a guest, made from the [secret] number that
/// stays on the guest's device. Opponents see it and it is kept with every
/// game, so it must not be enough to come back as that guest.
///
/// The database made the same for older games: migration guest_numbers.
String guestPublicId(String secret) =>
    'g_${sha256.convert(utf8.encode(secret)).toString().substring(0, 20)}';
