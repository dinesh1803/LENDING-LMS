import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// PIN lock state. The PIN only gates the screen; the database is protected
/// separately by its Keystore-held key. Only a salted PBKDF2 hash of the PIN is
/// stored, never the PIN.
class PinStore {
  PinStore([FlutterSecureStorage? s, this.iterations = 100000])
    : _s = s ?? const FlutterSecureStorage();
  final FlutterSecureStorage _s;
  final int iterations;
  static const _hashKey = 'lms_pin_hash',
      _saltKey = 'lms_pin_salt',
      _failKey = 'lms_pin_fails';

  Future<bool> get isSet async {
    try {
      return await _s.read(key: _hashKey) != null;
    } catch (_) {
      return false; // storage unavailable (e.g. tests): treat as no PIN
    }
  }

  Future<String> _hash(String pin, String salt) async {
    final k =
        await Pbkdf2(
          macAlgorithm: Hmac.sha256(),
          iterations: iterations,
          bits: 256,
        ).deriveKey(
          secretKey: SecretKey(utf8.encode(pin)),
          nonce: base64Decode(salt),
        );
    return base64Encode(await k.extractBytes());
  }

  Future<void> set(String pin) async {
    if (!RegExp(r'^\d{4,8}$').hasMatch(pin))
      throw ArgumentError('PIN must be 4 to 8 digits');
    final r = Random.secure();
    final salt = base64Encode(List.generate(16, (_) => r.nextInt(256)));
    await _s.write(key: _saltKey, value: salt);
    await _s.write(key: _hashKey, value: await _hash(pin, salt));
    await _s.write(key: _failKey, value: '0');
  }

  Future<void> clear() async {
    await _s.delete(key: _hashKey);
    await _s.delete(key: _saltKey);
    await _s.delete(key: _failKey);
  }

  /// Number of consecutive wrong attempts so far.
  Future<int> get failures async =>
      int.tryParse(await _s.read(key: _failKey) ?? '') ?? 0;

  Future<bool> verify(String pin) async {
    final salt = await _s.read(key: _saltKey);
    final hash = await _s.read(key: _hashKey);
    if (salt == null || hash == null) return true;
    final ok = await _hash(pin, salt) == hash;
    await _s.write(key: _failKey, value: ok ? '0' : '${await failures + 1}');
    return ok;
  }
}
