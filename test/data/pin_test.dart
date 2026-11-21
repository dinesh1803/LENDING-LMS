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
  test('PIN is hashed, verified, and wrong tries are counted', () async {
    final mem = _Mem();
    final s = PinStore(mem, 1000);
    expect(await s.isSet, isFalse);
    await s.set('4821');
    expect(mem.m.values.any((v) => v.contains('4821')), isFalse);
    expect(await s.verify('4821'), isTrue);
    expect(await s.verify('0000'), isFalse);
    expect(await s.failures, 1);
    expect(await s.verify('4821'), isTrue);
    expect(await s.failures, 0);
    expect(() => s.set('12'), throwsArgumentError);
    await s.clear();
    expect(await s.isSet, isFalse);
  });
}
