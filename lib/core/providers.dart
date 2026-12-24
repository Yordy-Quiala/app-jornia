import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/auth/auth_controller.dart';
import 'api_client.dart';
import 'token_storage.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());

ApiClient _client(Ref ref) => ApiClient(
      ref.watch(tokenStorageProvider),
      // Token caducado o revocado (o la empresa ha desactivado la app): fuera.
      onUnauthenticated: (error) => ref.read(authControllerProvider.notifier).sessionExpired(error),
    );

/// Cliente de la sesión (acceso, /me, cierre de sesión). Lo usa AuthController.
final apiClientProvider = Provider<ApiClient>(_client);

/// Quién tiene la sesión abierta (null sin sesión).
final sessionUserProvider = Provider<String?>((ref) {
  final auth = ref.watch(authControllerProvider);
  return auth is LoggedIn ? auth.me.email : null;
});

/// Cliente de las pantallas. Se crea de nuevo al cambiar de usuario, así que
/// todo lo que se lee con él se vuelve a cargar y nunca se ven los datos de la
/// cuenta anterior en el mismo móvil.
final apiProvider = Provider<ApiClient>((ref) {
  ref.watch(sessionUserProvider);
  return _client(ref);
});
