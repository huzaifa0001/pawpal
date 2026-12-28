import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Salted, repeated SHA-256 so that no readable password is ever stored.
class PasswordService {
  const PasswordService._();

  static const int _rounds = 5000;

  static String newSalt() {
    final random = Random.secure();
    return base64Url.encode(List.generate(16, (_) => random.nextInt(256)));
  }

  static String hash(String password, String salt) {
    final key = Hmac(sha256, utf8.encode(password));
    var digest = key.convert(utf8.encode(salt)).bytes;
    for (var i = 1; i < _rounds; i++) {
      digest = key.convert(digest).bytes;
    }
    return base64Url.encode(digest);
  }
}
