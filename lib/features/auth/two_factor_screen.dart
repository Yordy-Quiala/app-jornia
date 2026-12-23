import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import 'auth_controller.dart';
import 'login_screen.dart';

class TwoFactorScreen extends ConsumerStatefulWidget {
  const TwoFactorScreen({super.key});

  @override
  ConsumerState<TwoFactorScreen> createState() => _TwoFactorScreenState();
}

class _TwoFactorScreenState extends ConsumerState<TwoFactorScreen> {
  final _code = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_code.text.trim().length != 6) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authControllerProvider.notifier).verify(_code.text);
    } on ApiException catch (e) {
      if (!mounted) return;
      // Reto caducado o bloqueado: vuelta al login con el aviso
      if (e.fieldError('challenge') != null) {
        ref.read(authControllerProvider.notifier).cancelTwoFactor();
        return;
      }
      setState(() => _error = e.fieldError('code') ?? e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend() async {
    try {
      final message = await ref.read(authControllerProvider.notifier).resend();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final pending = ref.watch(authControllerProvider);
    if (pending is! TwoFactorPending) return const SizedBox.shrink();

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
                  const Icon(Icons.verified_user_outlined, size: 56, color: JorniaColors.indigo),
                  const SizedBox(height: 16),
                  Text(t.twoFactorTitle, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Text(pending.message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
                  if (pending.hint != null) ...[
                    const SizedBox(height: 16),
                    NoticeCard(icon: Icons.science_outlined, text: t.testCodeHint(pending.hint!), color: JorniaColors.amber),
                  ],
                  const SizedBox(height: 24),
                  TextField(
                    controller: _code,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 28, letterSpacing: 10, fontWeight: FontWeight.w600),
                    decoration: InputDecoration(labelText: t.code, errorText: _error, counterText: ''),
                    onChanged: (v) {
                      if (v.length == 6) _verify();
                    },
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _busy ? null : _verify,
                    child: _busy ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white)) : Text(t.verify),
                  ),
                  const SizedBox(height: 8),
                  TextButton(onPressed: _busy ? null : _resend, child: Text(t.resendCode)),
                  TextButton(
                    onPressed: _busy ? null : () => ref.read(authControllerProvider.notifier).cancelTwoFactor(),
                    child: Text(t.useOtherAccount),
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
