import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Result of hashing a password: both values are stored on the user row.
class PasswordHash {
  final String hash;
  final String salt;

  const PasswordHash({required this.hash, required this.salt});
}

/// PBKDF2-HMAC-SHA256 password hashing, done locally so login works offline.
///
/// The stored hash is `pbkdf2_sha256$<iterations>$<base64 key>` so the
/// iteration count can be raised later without breaking existing accounts.
class PasswordHasher {
  final int iterations;

  const PasswordHasher({this.iterations = 60000});

  static const _scheme = 'pbkdf2_sha256';

  Future<PasswordHash> hash(String password) async {
    final random = Random.secure();
    final salt = base64Encode(List.generate(16, (_) => random.nextInt(256)));
    final key = await _derive(password, salt, iterations);
    return PasswordHash(hash: '$_scheme\$$iterations\$$key', salt: salt);
  }

  Future<bool> verify(String password, String storedHash, String salt) async {
    final parts = storedHash.split(r'$');
    if (parts.length != 3 || parts[0] != _scheme) return false;
    final rounds = int.tryParse(parts[1]);
    if (rounds == null) return false;
    final key = await _derive(password, salt, rounds);
    return _constantTimeEquals(key, parts[2]);
  }

  /// Runs off the UI isolate: thousands of HMAC rounds would drop frames.
  static Future<String> _derive(String password, String salt, int rounds) =>
      Isolate.run(() => base64Encode(_pbkdf2(password, salt, rounds)));

  // A single 32-byte block is enough since SHA-256 outputs 32 bytes.
  static List<int> _pbkdf2(String password, String salt, int rounds) {
    final hmac = Hmac(sha256, utf8.encode(password));
    var block = hmac.convert([...base64Decode(salt), 0, 0, 0, 1]).bytes;
    final result = List<int>.of(block);
    for (var i = 1; i < rounds; i++) {
      block = hmac.convert(block).bytes;
      for (var j = 0; j < result.length; j++) {
        result[j] ^= block[j];
      }
    }
    return result;
  }

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}
