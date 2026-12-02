import 'package:flutter/services.dart' show PlatformException;
import 'package:local_auth/local_auth.dart';
import 'package:material_ui/material_ui.dart';

import 'pin_store.dart';

/// Wraps the app. Locks on start and after [timeout] in the background.
class AppLockGate extends StatefulWidget {
  const AppLockGate({
    super.key,
    required this.child,
    required this.store,
    this.timeout = const Duration(seconds: 30),
  });
  final Widget child;
  final PinStore store;
  final Duration timeout;
  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> with WidgetsBindingObserver {
  bool _checked = false, _locked = false;
  DateTime? _pausedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.store.isSet.then((set) {
      if (mounted)
        setState(() {
          _locked = set;
          _checked = true;
        });
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) async {
    if (s == AppLifecycleState.paused) _pausedAt = DateTime.now();
    if (s == AppLifecycleState.resumed && _pausedAt != null) {
      final away = DateTime.now().difference(_pausedAt!);
      _pausedAt = null;
      if (away >= widget.timeout && await widget.store.isSet && mounted)
        setState(() => _locked = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_checked) return const ColoredBox(color: Colors.black);
    return Stack(
      children: [
        ExcludeSemantics(excluding: _locked, child: widget.child),
        if (_locked)
          Positioned.fill(
            child: LockScreen(
              store: widget.store,
              onUnlock: () => setState(() => _locked = false),
            ),
          ),
      ],
    );
  }
}

class LockScreen extends StatefulWidget {
  const LockScreen({super.key, required this.store, required this.onUnlock});
  final PinStore store;
  final VoidCallback onUnlock;
  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen>
    with SingleTickerProviderStateMixin {
  static const _maxLen = 8;
  String _pin = '';
  String? _err;
  final _auth = LocalAuthentication();
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _device(auto: true));
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  /// Biometric / device screen-lock. Also the way back in after a forgotten PIN.
  Future<void> _device({bool auto = false}) async {
    try {
      if (!await _auth.isDeviceSupported()) return;
      final ok = await _auth.authenticate(localizedReason: 'Unlock Lending');
      if (!ok) return;
      // Unlock FIRST. Resetting the counter is best effort: if secure storage
      // is the thing that is broken, device unlock must still get the owner in.
      widget.onUnlock();
      try {
        await widget.store.deviceUnlocked();
      } catch (_) {}
    } catch (_) {
      // local_auth 3 throws LocalAuthException, which is not a PlatformException
      if (!auto && mounted) setState(() => _err = 'Device unlock unavailable');
    }
  }

  bool _busy = false; // one submit at a time

  void _digit(String d) {
    if (_busy || _pin.length >= _maxLen) return;
    setState(() {
      _pin += d;
      _err = null; // a new attempt starts: old error goes away
    });
  }

  void _back() {
    if (_busy || _pin.isEmpty) return;
    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
      _err = null;
    });
  }

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _pin = ''; // always start the next attempt from empty
      _err = message;
    });
    _shake.forward(from: 0);
  }

  Future<void> _submit() async {
    if (_busy || _pin.isEmpty) return;
    _busy = true;
    final entered = _pin;
    try {
      if (await widget.store.hardStopped) {
        _fail('Too many wrong tries. Use device unlock below.');
        return;
      }
      if (await widget.store.verify(entered)) {
        widget.onUnlock();
      } else {
        final n = await widget.store.failures;
        final wait = await widget.store.lockRemaining;
        _fail(
          wait > Duration.zero
              ? 'Too many wrong tries. Wait ${wait.inSeconds + 1} s, or use device unlock below.'
              : 'Wrong PIN${n >= 3 ? ' ($n tries). Use device unlock below.' : ''}',
        );
      }
    } on PlatformException {
      _fail('Secure storage unavailable. Try again, or use device unlock.');
    } finally {
      _busy = false;
    }
  }

  Widget _key(Widget child, VoidCallback? onTap, {Key? key}) {
    return Padding(
      padding: const EdgeInsets.all(6),
      child: SizedBox(
        width: 72,
        height: 60,
        child: FilledButton.tonal(
          key: key,
          style: FilledButton.styleFrom(
            padding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          ),
          onPressed: onTap,
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final scheme = t.colorScheme;
    Widget digit(String d) => _key(
      Text(d, style: t.textTheme.headlineSmall),
      () => _digit(d),
      key: ValueKey('pin-$d'),
    );
    return Material(
      color: scheme.surface,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 340),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.lock_outline, size: 36, color: scheme.onPrimaryContainer),
                  ),
                  const SizedBox(height: 14),
                  Text('Enter PIN', style: t.textTheme.titleLarge),
                  const SizedBox(height: 18),
                  AnimatedBuilder(
                    animation: _shake,
                    builder: (_, child) => Transform.translate(
                      offset: Offset(
                        (1 - _shake.value) * 10 * (_shake.isAnimating ? (((_shake.value * 12).floor().isEven) ? 1 : -1) : 0),
                        0,
                      ),
                      child: child,
                    ),
                    child: SizedBox(
                      height: 20,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < (_pin.length < 4 ? 4 : _pin.length); i++)
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              margin: const EdgeInsets.symmetric(horizontal: 7),
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: i < _pin.length ? scheme.primary : Colors.transparent,
                                border: Border.all(
                                  color: _err != null ? scheme.error : scheme.outline,
                                  width: 1.6,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 44,
                    child: Center(
                      child: Text(
                        _err ?? '',
                        key: const ValueKey('pin-error'),
                        textAlign: TextAlign.center,
                        style: t.textTheme.bodySmall?.copyWith(color: scheme.error),
                      ),
                    ),
                  ),
                  for (final row in const [
                    ['1', '2', '3'],
                    ['4', '5', '6'],
                    ['7', '8', '9'],
                  ])
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [for (final d in row) digit(d)],
                    ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _key(const Icon(Icons.backspace_outlined), _back, key: const ValueKey('pin-back')),
                      digit('0'),
                      _key(const Icon(Icons.check), _submit, key: const ValueKey('pin-ok')),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: _device,
                    icon: const Icon(Icons.fingerprint),
                    label: const Text('Use fingerprint / device lock'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
