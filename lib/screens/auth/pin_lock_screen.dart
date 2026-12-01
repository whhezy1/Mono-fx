import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/app_controller.dart';
import '../../theme/mono_theme.dart';

class PinLockScreen extends ConsumerStatefulWidget {
  const PinLockScreen({super.key});
  @override
  ConsumerState<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends ConsumerState<PinLockScreen> {
  String _pin = '';
  bool _error = false;
  bool _bioAttempted = false;
  String? _bioLabel;
  String? _bioMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _tryBiometric());
  }

  Future<void> _tryBiometric() async {
    if (_bioAttempted || !mounted) return;
    if (!ref.read(appControllerProvider).settings.biometricOn) return;
    _bioAttempted = true;

    final ctrl = ref.read(appControllerProvider.notifier);
    if (!await ctrl.biometricsAvailable()) {
      if (mounted) setState(() => _bioMessage = 'BIOMETRIC UNAVAILABLE — USE PIN');
      return;
    }
    final types = await ctrl.availableBiometrics();
    if (!mounted) return;
    setState(() => _bioLabel = ctrl.biometricLabel(types));
    final ok = await ctrl.authenticateBiometric();
    if (!mounted) return;
    if (ok) {
      ctrl.unlockWithBiometric();
    } else {
      setState(() => _bioMessage = 'BIOMETRIC CANCELLED — USE PIN');
    }
  }

  void _retryBiometric() {
    _bioAttempted = false;
    _bioMessage = null;
    _tryBiometric();
  }

  void _tap(String k) {
    HapticFeedback.lightImpact();
    setState(() => _error = false);
    if (k == '⌫') {
      if (_pin.isNotEmpty) setState(() => _pin = _pin.substring(0, _pin.length - 1));
      return;
    }
    if (_pin.length >= 4) return;
    setState(() => _pin += k);
    if (_pin.length == 4) {
      final ok = ref.read(appControllerProvider.notifier).unlock(_pin);
      if (!ok) {
        HapticFeedback.heavyImpact();
        setState(() { _error = true; _pin = ''; });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appControllerProvider);
    final t = context.mono;
    final mono = context.monoText;
    final bio = app.settings.biometricOn;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('◐', style: TextStyle(color: t.fg, fontSize: 40)),
                const SizedBox(height: 12),
                Text(bio ? 'BIOMETRIC UNLOCK' : 'ENTER PASSCODE', style: mono.labelSmall?.copyWith(color: t.z400, fontSize: 11, letterSpacing: 2)),
                const SizedBox(height: 20),
                if (bio) ...[
                  OutlinedButton.icon(
                    onPressed: _retryBiometric,
                    icon: Icon(_bioLabel == 'FACE ID' ? Icons.face_outlined : Icons.fingerprint, color: t.fg),
                    label: Text('USE ${_bioLabel ?? 'BIOMETRIC'}', style: const TextStyle(letterSpacing: 1.2)),
                    style: OutlinedButton.styleFrom(foregroundColor: t.fg, side: BorderSide(color: t.line), minimumSize: const Size.fromHeight(50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 16,
                    child: _bioMessage != null
                        ? Text(_bioMessage!, style: mono.labelSmall?.copyWith(color: t.z300, fontSize: 9, letterSpacing: 1))
                        : null,
                  ),
                  Text('OR ENTER PASSCODE', style: mono.labelSmall?.copyWith(color: t.z500, fontSize: 9, letterSpacing: 1.5)),
                  const SizedBox(height: 16),
                ],
                Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(4, (i) {
                  final filled = i < _pin.length;
                  return Container(margin: const EdgeInsets.symmetric(horizontal: 8), width: 14, height: 14, decoration: BoxDecoration(shape: BoxShape.circle, color: filled ? t.fg : Colors.transparent, border: Border.all(color: _error ? t.z300 : t.line, width: 1.5)));
                })),
                const SizedBox(height: 12),
                SizedBox(height: 20, child: _error ? Text('INCORRECT PIN', style: mono.labelSmall?.copyWith(color: t.z400, fontSize: 10, letterSpacing: 1.5)) : null),
                const SizedBox(height: 24),
                ...[['1','2','3'],['4','5','6'],['7','8','9'],['','0','⌫']].map((row) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(children: row.map((k) => Expanded(child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: k.isEmpty ? const SizedBox(height: 56) : Material(
                      color: t.panel,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(onTap: () => _tap(k), borderRadius: BorderRadius.circular(16), child: Container(height: 56, alignment: Alignment.center, decoration: BoxDecoration(border: Border.all(color: t.line), borderRadius: BorderRadius.circular(16)), child: Text(k, style: TextStyle(color: t.fg, fontSize: 22, fontWeight: FontWeight.w600)))),
                    ),
                  ))).toList()),
                )),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
