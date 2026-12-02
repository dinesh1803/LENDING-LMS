import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lms_app/features/security/app_lock.dart';
import 'package:lms_app/features/security/pin_store.dart';

class _FakeStore extends PinStore {
  int fails = 0;
  @override
  Future<bool> get hardStopped async => false;
  @override
  Future<int> get failures async => fails;
  @override
  Future<Duration> get lockRemaining async => Duration.zero;
  @override
  Future<bool> verify(String pin) async {
    if (pin == '1234') return true;
    fails++;
    return false;
  }
}

void main() {
  testWidgets('wrong PIN clears the entry and the error each attempt', (t) async {
    var unlocked = false;
    await t.pumpWidget(MaterialApp(
      home: LockScreen(store: _FakeStore(), onUnlock: () => unlocked = true),
    ));
    Future<void> enter(String s) async {
      for (final d in s.split('')) {
        await t.tap(find.byKey(ValueKey('pin-$d')));
        await t.pump();
      }
    }

    String err() => (t.widget(find.byKey(const ValueKey('pin-error'))) as Text).data!;

    await enter('9999');
    await t.tap(find.byKey(const ValueKey('pin-ok')));
    await t.pump(const Duration(milliseconds: 500));
    expect(err(), contains('Wrong PIN'));

    // Second attempt starts empty: typing one digit clears the old error.
    await enter('1');
    expect(err(), isEmpty);
    await enter('234');
    await t.tap(find.byKey(const ValueKey('pin-ok')));
    await t.pump(const Duration(milliseconds: 500));
    expect(unlocked, isTrue); // would be false if '9999' had stayed in the field
  });
}
