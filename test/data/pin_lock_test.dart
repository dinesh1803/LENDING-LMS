import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lms_app/features/security/pin_store.dart';

class _Mem implements FlutterSecureStorage {
  final m = <String, String>{};
  @override
  Future<String?> read({required String key, dynamic iOptions, dynamic aOptions, dynamic lOptions, dynamic webOptions, dynamic mOptions, dynamic wOptions}) async => m[key];
  @override
  Future<void> write({required String key, required String? value, dynamic iOptions, dynamic aOptions, dynamic lOptions, dynamic webOptions, dynamic mOptions, dynamic wOptions}) async {
    if (value == null) { m.remove(key); } else { m[key] = value; }
  }
  @override
  Future<void> delete({required String key, dynamic iOptions, dynamic aOptions, dynamic lOptions, dynamic webOptions, dynamic mOptions, dynamic wOptions}) async => m.remove(key);
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  setUp(PinStore.resetMonotonicForTest);
  test('lockout after 5 wrong PINs, half-written store fails closed', () async {
    final mem = _Mem();
    final s = PinStore(mem, 1000);
    await s.set('4821');
    for (var i = 0; i < PinStore.freeTries; i++) {
      expect(await s.verify('0000'), isFalse);
    }
    expect(await s.lockRemaining, greaterThan(Duration.zero));
    expect(await s.verify('4821'), isFalse); // correct PIN refused while locked
    mem.m.remove('lms_pin_locked_until');
    PinStore.resetMonotonicForTest(); // the in-process guard would still hold the delay
    expect(await s.verify('4821'), isTrue);
    mem.m.remove('lms_pin_salt'); // corrupt store
    expect(await s.verify('4821'), isFalse);
  });

  test('two PinStore instances share one serialised counter', () async {
    final mem = _Mem();
    final a = PinStore(mem, 1000), b = PinStore(mem, 1000);
    await a.set('4821');
    await Future.wait([
      for (var i = 0; i < 4; i++) (i.isEven ? a : b).verify('0000'),
    ]);
    expect(await a.failures, 4); // none lost across instances
  });

  test('hard stop only after device unlock has worked once; never a permanent lock-out', () async {
    final mem = _Mem();
    final s = PinStore(mem, 1000);
    await s.set('4821');
    mem.m['lms_pin_fails'] = '${PinStore.hardStop}';
    // owner never used fingerprint / screen lock: no hard stop, only the delay
    expect(await s.hardStopped, isFalse);
    expect(await s.verify('4821'), isTrue);
    // after a proven device unlock the hard stop applies...
    await s.deviceUnlocked();
    mem.m['lms_pin_fails'] = '${PinStore.hardStop}';
    expect(await s.hardStopped, isTrue);
    expect(await s.verify('4821'), isFalse);
    // ...and a device unlock clears it
    await s.deviceUnlocked();
    expect(await s.hardStopped, isFalse);
    expect(await s.verify('4821'), isTrue);
  });

  test('a correct PIN alone does not count as proof of device unlock', () async {
    final mem = _Mem();
    final s = PinStore(mem, 1000);
    await s.set('4821');
    expect(await s.verify('4821'), isTrue);
    expect(await s.deviceUnlockProven, isFalse);
  });
}
