import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/config.dart';
import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../auth/me.dart';

final _devicesProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) {
  return ref.watch(apiProvider).get('/me/devices');
});

/// Mi perfil: lo mismo que «Mi perfil» de la web (PUT /me) más las sesiones
/// abiertas en la app (GET/DELETE /me/devices).
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    if (auth is! LoggedIn) return const SizedBox.shrink();
    final me = auth.me;

    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(authControllerProvider.notifier).refreshMe();
        ref.invalidate(_devicesProvider);
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          _Header(me: me),
          const SizedBox(height: 12),
          // La clave cambia con los datos del servidor para rehacer el formulario tras guardar.
          _ProfileForm(key: ValueKey('${me.name}|${me.email}|${me.phone}|${me.locale}'), me: me),
          const SizedBox(height: 12),
          const _PasswordForm(),
          const SizedBox(height: 12),
          const _Devices(),
          const SizedBox(height: 24),
          Center(child: Text('Jornia ${AppConfig.appVersion}', style: const TextStyle(color: Colors.black38, fontSize: 12))),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.me});

  final Me me;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final employee = me.employee;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: JorniaColors.indigo,
              child: Text(me.initials, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(me.name, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                Text([me.companyName, me.roleLabel].whereType<String>().join(' · '), style: const TextStyle(color: Colors.black54)),
              ]),
            ),
          ]),
          if (employee != null) ...[
            const Divider(height: 24),
            InfoRow(t.employeeCode, employee['code'] as String?),
            InfoRow(t.jobTitle, employee['job_title'] as String?),
            InfoRow(t.department, employee['department'] as String?),
            InfoRow(t.status, employee['status_label'] as String?),
            const SizedBox(height: 4),
            Text(t.employeeDataHelp, style: const TextStyle(fontSize: 12, color: Colors.black45)),
          ],
        ]),
      ),
    );
  }
}

class _ProfileForm extends ConsumerStatefulWidget {
  const _ProfileForm({super.key, required this.me});

  final Me me;

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.me.name);
  late final _email = TextEditingController(text: widget.me.email);
  late final _phone = TextEditingController(text: widget.me.phone ?? '');
  final _current = TextEditingController();
  late String _locale = widget.me.locale;
  bool _busy = false;
  ApiException? _error;

  @override
  void initState() {
    super.initState();
    _email.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _current.dispose();
    super.dispose();
  }

  bool get _emailChanged => _email.text.trim().toLowerCase() != widget.me.email.toLowerCase();

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final response = await ref.read(apiProvider).put('/me', {
        'name': _name.text.trim(),
        'email': _email.text.trim(),
        'phone': _phone.text.trim().isEmpty ? null : _phone.text.trim(),
        'locale': _locale,
        if (_emailChanged) 'current_password': _current.text,
      });
      if (!mounted) return;
      showActionResult(context, response);
      // Recarga /me: nombre, correo e idioma de la app al momento.
      await ref.read(authControllerProvider.notifier).refreshMe();
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _form,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(t.personalData, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 12),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: t.name, prefixIcon: const Icon(Icons.person_outline), errorText: _error?.fieldError('name')),
              validator: (v) => (v?.trim().isEmpty ?? true) ? t.requiredField : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: InputDecoration(labelText: t.email, prefixIcon: const Icon(Icons.mail_outline), errorText: _error?.fieldError('email')),
              validator: (v) {
                final text = v?.trim() ?? '';
                if (text.isEmpty) return t.requiredField;
                if (!text.contains('@') || !text.contains('.')) return t.invalidEmail;
                return null;
              },
            ),
            if (_emailChanged) ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _current,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: t.currentPassword,
                  helperText: t.currentPasswordForEmail,
                  prefixIcon: const Icon(Icons.lock_outline),
                  errorText: _error?.fieldError('current_password'),
                ),
                validator: (v) => (v?.isEmpty ?? true) ? t.requiredField : null,
              ),
            ],
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              maxLength: 30,
              decoration: InputDecoration(labelText: t.phone, prefixIcon: const Icon(Icons.phone_outlined), errorText: _error?.fieldError('phone'), counterText: ''),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _locale,
              decoration: InputDecoration(labelText: t.language, prefixIcon: const Icon(Icons.translate), errorText: _error?.fieldError('locale')),
              items: const [
                DropdownMenuItem(value: 'es', child: Text('Español')),
                DropdownMenuItem(value: 'en', child: Text('English')),
              ],
              onChanged: (v) => setState(() => _locale = v ?? _locale),
            ),
            if (_error != null && _error!.errors.isEmpty) ...[const SizedBox(height: 12), FormErrorBox(messages: [_error!.message])],
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _busy ? null : _save,
              icon: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.check),
              label: Text(t.saveChanges),
            ),
          ]),
        ),
      ),
    );
  }
}

class _PasswordForm extends ConsumerStatefulWidget {
  const _PasswordForm();

  @override
  ConsumerState<_PasswordForm> createState() => _PasswordFormState();
}

class _PasswordFormState extends ConsumerState<_PasswordForm> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure = true;
  bool _busy = false;
  ApiException? _error;

  @override
  void dispose() {
    _current.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final response = await ref.read(apiProvider).put('/me', {
        'current_password': _current.text,
        'password': _password.text,
        'password_confirmation': _confirm.text,
      });
      if (!mounted) return;
      showActionResult(context, response);
      _current.clear();
      _password.clear();
      _confirm.clear();
      // Con contraseña nueva se cierran las demás sesiones.
      ref.invalidate(_devicesProvider);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final toggle = IconButton(icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined), onPressed: () => setState(() => _obscure = !_obscure));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _form,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(t.changePassword, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 4),
            Text(t.changePasswordHelp, style: const TextStyle(fontSize: 12, color: Colors.black54)),
            const SizedBox(height: 12),
            TextFormField(
              controller: _current,
              obscureText: _obscure,
              decoration: InputDecoration(labelText: t.currentPassword, prefixIcon: const Icon(Icons.lock_outline), errorText: _error?.fieldError('current_password')),
              validator: (v) => (v?.isEmpty ?? true) ? t.requiredField : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _password,
              obscureText: _obscure,
              decoration: InputDecoration(labelText: t.newPassword, prefixIcon: const Icon(Icons.key_outlined), suffixIcon: toggle, errorText: _error?.fieldError('password')),
              validator: (v) => (v?.length ?? 0) < 8 ? t.minLength(8) : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _confirm,
              obscureText: _obscure,
              decoration: InputDecoration(labelText: t.confirmPassword, prefixIcon: const Icon(Icons.key_outlined)),
              validator: (v) => v != _password.text ? t.passwordsDontMatch : null,
            ),
            if (_error != null && _error!.errors.isEmpty) ...[const SizedBox(height: 12), FormErrorBox(messages: [_error!.message])],
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _busy ? null : _save,
              icon: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.shield_outlined),
              label: Text(t.updatePassword),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Devices extends ConsumerWidget {
  const _Devices();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final devices = ref.watch(_devicesProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(t.myDevices, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 4),
          devices.when(
            loading: () => const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
            error: (e, _) => Padding(padding: const EdgeInsets.all(8), child: Text('$e')),
            data: (data) {
              final list = (data['data'] as List? ?? const []).cast<Map<String, dynamic>>();
              return Column(children: [
                for (final d in list)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(switch (d['platform']) {
                      'ios' => Icons.phone_iphone,
                      'android' => Icons.phone_android,
                      _ => Icons.devices_other,
                    }),
                    title: Text(d['name'] as String? ?? ''),
                    subtitle: Text(d['current'] == true
                        ? t.thisDevice
                        : t.lastUsed(d['last_used_at'] == null ? '—' : fmtMoment(context, d['last_used_at'] as String?))),
                    trailing: d['current'] == true
                        ? const Icon(Icons.check_circle, color: JorniaColors.emerald)
                        : TextButton(
                            style: TextButton.styleFrom(foregroundColor: JorniaColors.rose),
                            onPressed: () async {
                              final ok = await confirmDialog(context, message: t.closeSessionConfirm(d['name'] as String? ?? ''), confirmLabel: t.closeSession, destructive: true);
                              if (!ok || !context.mounted) return;
                              final done = await runAction(context, () => ref.read(apiProvider).delete('/me/devices/${d['id']}'));
                              if (done) ref.invalidate(_devicesProvider);
                            },
                            child: Text(t.closeSession),
                          ),
                  ),
              ]);
            },
          ),
        ]),
      ),
    );
  }
}
