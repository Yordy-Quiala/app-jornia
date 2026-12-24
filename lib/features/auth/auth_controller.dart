import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/config.dart';
import '../../core/providers.dart';
import 'me.dart';

/// Estados de la sesión.
sealed class AuthState {
  const AuthState();
}

/// Arrancando: comprobando si hay un token guardado.
class AuthChecking extends AuthState {
  const AuthChecking();
}

class LoggedOut extends AuthState {
  const LoggedOut({this.notice, this.expired = false, this.appDisabled = false});

  /// Aviso del servidor que mostrar en el login (app desactivada...).
  final String? notice;

  /// La sesión ha caducado (se muestra un aviso traducido en la app).
  final bool expired;

  /// Su empresa no tiene habilitado el acceso desde la app.
  final bool appDisabled;
}

/// Contraseña correcta; falta el código de 6 dígitos enviado por correo.
class TwoFactorPending extends AuthState {
  const TwoFactorPending({required this.challenge, required this.email, required this.message, this.hint});

  final String challenge;
  final String email;
  final String message;

  /// Solo mientras el servidor no tiene correo real (modo pruebas).
  final String? hint;
}

class LoggedIn extends AuthState {
  const LoggedIn(this.me);

  final Me me;
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(AuthController.new);

class AuthController extends Notifier<AuthState> {
  ApiClient get _api => ref.read(apiClientProvider);

  @override
  AuthState build() {
    Future.microtask(_restore);
    return const AuthChecking();
  }

  /// Al abrir la app: si hay token guardado y sigue valiendo, dentro.
  Future<void> _restore() async {
    final token = await ref.read(tokenStorageProvider).read();
    if (token == null) {
      state = const LoggedOut();
      return;
    }
    await _loadMe();
  }

  Future<void> _loadMe() async {
    try {
      state = LoggedIn(Me.fromJson(await _api.get('/me')));
    } on ApiException catch (e) {
      if (e.endsSession) return; // sessionExpired ya ha cambiado el estado
      await ref.read(tokenStorageProvider).clear();
      state = LoggedOut(notice: e.code == 'app_disabled' ? null : e.message, appDisabled: e.code == 'app_disabled');
    }
  }

  /// Vuelve a leer /me (por ejemplo, después de editar el perfil o el idioma).
  Future<void> refreshMe() async {
    if (state is! LoggedIn) return;
    try {
      state = LoggedIn(Me.fromJson(await _api.get('/me')));
    } on ApiException {
      // Si la sesión ya no vale, sessionExpired cambia el estado; si no, se queda como estaba.
    }
  }

  /// Paso 1: correo y contraseña. Lanza [ApiException] si algo falla.
  Future<void> login(String email, String password) async {
    final response = await _api.post('/auth/login', {
      'email': email.trim(),
      'password': password,
      'device_name': AppConfig.deviceName,
      'platform': AppConfig.platform,
      'app_version': AppConfig.appVersion,
    });

    if (response['two_factor_required'] == true) {
      state = TwoFactorPending(
        challenge: response['challenge'] as String,
        email: response['email'] as String,
        message: response['message'] as String,
        hint: response['hint'] as String?,
      );
      return;
    }

    await _signIn(response);
  }

  /// Paso 2: el código de verificación.
  Future<void> verify(String code) async {
    final pending = state;
    if (pending is! TwoFactorPending) return;

    await _signIn(await _api.post('/auth/two-factor', {'challenge': pending.challenge, 'code': code.trim()}));
  }

  /// Reenvía el código. Devuelve el mensaje del servidor.
  Future<String> resend() async {
    final pending = state;
    if (pending is! TwoFactorPending) return '';

    final response = await _api.post('/auth/two-factor/resend', {'challenge': pending.challenge});
    state = TwoFactorPending(
      challenge: pending.challenge,
      email: pending.email,
      message: pending.message,
      hint: response['hint'] as String? ?? pending.hint,
    );
    return response['message'] as String? ?? '';
  }

  /// Volver a la pantalla de correo y contraseña.
  void cancelTwoFactor() => state = const LoggedOut();

  /// «¿Olvidaste tu contraseña?». Devuelve el mensaje del servidor.
  Future<String> forgotPassword(String email) async {
    final response = await _api.post('/auth/password/forgot', {'email': email.trim()});
    return response['message'] as String? ?? '';
  }

  Future<void> logout() async {
    try {
      await _api.post('/auth/logout');
    } on ApiException {
      // Aunque falle (sin conexión), el token se borra del móvil.
    }
    await ref.read(tokenStorageProvider).clear();
    state = const LoggedOut();
  }

  /// El servidor ha rechazado el token (caducado, revocado o app desactivada).
  Future<void> sessionExpired(ApiException error) async {
    await ref.read(tokenStorageProvider).clear();
    // App desactivada o sin empresa: el mensaje del servidor lo explica.
    state = LoggedOut(
      notice: error.isUnauthenticated || error.code == 'app_disabled' ? null : error.message,
      expired: error.isUnauthenticated,
      appDisabled: error.code == 'app_disabled',
    );
  }

  Future<void> _signIn(Map<String, dynamic> response) async {
    await ref.read(tokenStorageProvider).write(response['token'] as String);
    await _loadMe();
  }
}
