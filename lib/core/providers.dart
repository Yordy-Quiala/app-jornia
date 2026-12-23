import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/auth/auth_controller.dart';
import 'api_client.dart';
import 'token_storage.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(
    ref.watch(tokenStorageProvider),
    // Token caducado o revocado (o la empresa ha desactivado la app): fuera.
    onUnauthenticated: (error) => ref.read(authControllerProvider.notifier).sessionExpired(error),
  );
});
