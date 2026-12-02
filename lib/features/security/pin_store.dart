import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/services.dart' show PlatformException;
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
      _failKey = 'lms_pin_fails',
      _lockKey = 'lms_pin_locked_until',
      _proofKey = 'lms_device_unlock_ok';
  static const freeTries = 5; // wrong tries before a growing delay starts
  static const hardStop = 10; // then PIN entry stops until device unlock works
  // The hard stop only applies once the owner has unlocked with fingerprint /
  // screen lock at least once on this phone (so the way back in is proven to
  // work). Until then only the growing delay applies and nobody can be locked out.

  Future<bool> get isSet async {
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        return await _s.read(key: _hashKey) != null;
      } on PlatformException {
        // transient Keystore error: retry once
        await Future<void>.delayed(const Duration(milliseconds: 300));
      } catch (_) {
        return false; // no plugin at all (unit/widget tests): treat as no PIN
      }
    }
    return true; // still failing: fail CLOSED (lock), never open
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
    await _s.delete(key: _lockKey);
  }

  Future<void> clear() async {
    for (final k in [_hashKey, _saltKey, _failKey, _lockKey]) {
      await _s.delete(key: k);
    }
  }

  Future<bool> get deviceUnlockProven async {
    try {
      return await _s.read(key: _proofKey) != null;
    } catch (_) {
      return false;
    }
  }

  /// True when PIN entry is refused until a device unlock succeeds.
  Future<bool> get hardStopped async =>
      await deviceUnlockProven && await failures >= hardStop;

  /// Called after a successful fingerprint / device-lock unlock: records that
  /// the way back in works, and clears the wrong-PIN counter and delay.
  Future<void> deviceUnlocked() async {
    await _s.write(key: _proofKey, value: '1');
    await resetFailures();
  }

  Future<void> resetFailures() async {
    _monoUntilMs = 0;
    await _s.write(key: _failKey, value: '0');
    await _s.delete(key: _lockKey);
  }

  /// Number of consecutive wrong attempts so far.
  Future<int> get failures async =>
      int.tryParse(await _s.read(key: _failKey) ?? '') ?? 0;

  // In-process monotonic guard: moving the phone clock forward cannot shorten a
  // delay while the app process lives. Lost on process death (see S1 limits).
  static final Stopwatch _sw = Stopwatch()..start();
  static int _monoUntilMs = 0;

  /// Tests only: forget the in-process delay.
  static void resetMonotonicForTest() => _monoUntilMs = 0;

  Future<Duration> get lockRemaining async {
    final until = int.tryParse(await _s.read(key: _lockKey) ?? '') ?? 0;
    final wall = until - DateTime.now().millisecondsSinceEpoch;
    final mono = _monoUntilMs - _sw.elapsedMilliseconds;
    final left = wall > mono ? wall : mono;
    return left > 0 ? Duration(milliseconds: left) : Duration.zero;
  }

  static bool _ctEq(String a, String b) {
    if (a.length != b.length) return false;
    var d = 0;
    for (var i = 0; i < a.length; i++) {
      d |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return d == 0;
  }

  // STATIC: the lock gate and the Settings page each hold their own PinStore,
  // so the queue must be shared by all instances. Verifications run one after
  // another, so two callers cannot read the same failure count and lose a guess.
  static Future<void> _queue = Future<void>.value();

  /// True when the PIN is right (or none is set). False for a wrong PIN, during
  /// a lock-out, after the hard stop (see [hardStopped]) and for a
  /// half-written store (fail closed). A Keystore error is rethrown as
  /// [PlatformException] so the UI can say "secure storage unavailable".
  Future<bool> verify(String pin) {
    final run = _queue.then((_) => _verify(pin));
    _queue = run.then<void>((_) {}, onError: (_) {});
    return run;
  }

  Future<bool> _verify(String pin) async {
    final salt = await _s.read(key: _saltKey);
    final hash = await _s.read(key: _hashKey);
    if (salt == null && hash == null) return true; // no PIN configured
    if (salt == null || hash == null) return false; // half-written: fail closed
    if (await lockRemaining > Duration.zero) return false;
    if (await hardStopped) return false;
    final ok = _ctEq(await _hash(pin, salt), hash);
    if (ok) {
      await resetFailures();
    } else {
      final n = await failures + 1;
      await _s.write(key: _failKey, value: '$n');
      if (n >= freeTries) {
        final secs = 30 * (1 << (n - freeTries).clamp(0, 5)); // 30 s ... 16 min
        final until = DateTime.now().add(Duration(seconds: secs));
        _monoUntilMs = _sw.elapsedMilliseconds + secs * 1000;
        await _s.write(key: _lockKey, value: '${until.millisecondsSinceEpoch}');
      }
    }
    return ok;
  }
}
