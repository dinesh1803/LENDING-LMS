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

class _LockScreenState extends State<LockScreen> {
  final _c = TextEditingController();
  String? _err;
  final _auth = LocalAuthentication();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _device(auto: true));
  }

  @override
  void dispose() {
    _c.dispose();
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

  Future<void> _submit() async {
    if (_busy) return;
    _busy = true;
    try {
      if (await widget.store.hardStopped) {
        _c.clear();
        if (mounted) {
          setState(() => _err = 'Too many wrong tries. Use device unlock below.');
        }
        return;
      }
      if (await widget.store.verify(_c.text)) {
        widget.onUnlock();
      } else {
        final n = await widget.store.failures;
        final wait = await widget.store.lockRemaining;
        _c.clear();
        if (mounted) {
          setState(
            () => _err = wait > Duration.zero
                ? 'Too many wrong tries. Wait ${wait.inSeconds + 1} s, or use device unlock below.'
                : 'Wrong PIN${n >= 3 ? ' ($n tries). Use device unlock below.' : ''}',
          );
        }
      }
    } on PlatformException {
      if (mounted) {
        setState(() => _err = 'Secure storage unavailable. Try again, or use device unlock.');
      }
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Material(
      color: t.colorScheme.surface,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.lock_outline,
                    size: 48,
                    color: t.colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text('Enter PIN', style: t.textTheme.titleLarge),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _c,
                    autofocus: true,
                    obscureText: true,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    maxLength: 8,
                    decoration: InputDecoration(
                      errorText: _err,
                      counterText: '',
                    ),
                    onSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _submit,
                      child: const Text('Unlock'),
                    ),
                  ),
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
