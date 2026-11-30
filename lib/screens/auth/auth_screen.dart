import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/app_controller.dart';
import '../../theme/mono_theme.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  bool _signUp = false;
  bool _showPass = false;
  // reserved for local reset confirmation flow
  String? _error;
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  void _submit() {
    final ctrl = ref.read(appControllerProvider.notifier);
    final err = _signUp
        ? ctrl.signUp(_name.text, _email.text, _pass.text)
        : ctrl.signIn(_email.text, _pass.text);
    setState(() => _error = err);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.mono;
    final mono = context.monoText;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 24),
                  Text('◐', style: TextStyle(fontSize: 44, color: t.fg), textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  Text('MONO FX', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 2)),
                  const SizedBox(height: 8),
                  Text('STRICTLY BLACK & WHITE CURRENCY CONSOLE', textAlign: TextAlign.center, style: mono.labelSmall?.copyWith(color: t.z500, letterSpacing: 1.8, fontSize: 10)),
                  const SizedBox(height: 32),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: t.panel, borderRadius: BorderRadius.circular(28), border: Border.all(color: t.line)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(_signUp ? 'CREATE ACCOUNT' : 'SIGN IN', style: mono.labelSmall?.copyWith(color: t.z400, letterSpacing: 2, fontSize: 10)),
                        const SizedBox(height: 16),
                        if (_signUp) ...[
                          _field(_name, 'Name', t),
                          const SizedBox(height: 12),
                        ],
                        _field(_email, 'Email', t, keyboard: TextInputType.emailAddress),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _pass,
                          obscureText: !_showPass,
                          style: TextStyle(color: t.fg),
                          decoration: InputDecoration(
                            labelText: 'Password',
                            suffixIcon: IconButton(
                              onPressed: () => setState(() => _showPass = !_showPass),
                              icon: Icon(_showPass ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: t.z500),
                            ),
                          ),
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 12),
                          Text(_error!, style: mono.labelSmall?.copyWith(color: t.fg, fontSize: 10, letterSpacing: 1)),
                        ],
                        const SizedBox(height: 18),
                        FilledButton(
                          onPressed: _submit,
                          style: FilledButton.styleFrom(backgroundColor: t.fg, foregroundColor: t.bg, minimumSize: const Size.fromHeight(52), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                          child: Text(_signUp ? 'CREATE ACCOUNT' : 'SIGN IN', style: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.2)),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: () => setState(() { _signUp = !_signUp; _error = null; }),
                          style: OutlinedButton.styleFrom(foregroundColor: t.fg, side: BorderSide(color: t.line), minimumSize: const Size.fromHeight(48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                          child: Text(_signUp ? 'HAVE AN ACCOUNT? SIGN IN' : 'CREATE ACCOUNT', style: const TextStyle(fontSize: 12, letterSpacing: 1)),
                        ),
                        const SizedBox(height: 12),
                        Row(children: [
                          Expanded(child: _miniBtn(context, 'DEMO', () => ref.read(appControllerProvider.notifier).demo())),
                          const SizedBox(width: 10),
                          Expanded(child: _miniBtn(context, 'GUEST', () => ref.read(appControllerProvider.notifier).guest())),
                        ]),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Mock local auth — accounts stay on this device.', textAlign: TextAlign.center, style: mono.labelSmall?.copyWith(color: t.z600, fontSize: 10, letterSpacing: 1)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label, MonoTokens t, {TextInputType? keyboard}) {
    return TextField(
      controller: c,
      keyboardType: keyboard,
      style: TextStyle(color: t.fg),
      decoration: InputDecoration(labelText: label),
    );
  }

  Widget _miniBtn(BuildContext context, String label, VoidCallback onTap) {
    final t = context.mono;
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(foregroundColor: t.z300, side: BorderSide(color: t.line), minimumSize: const Size.fromHeight(44), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
      child: Text(label, style: const TextStyle(fontSize: 11, letterSpacing: 1.2)),
    );
  }
}
