import 'package:dio/dio.dart';

import 'config.dart';
import 'token_storage.dart';

/// Error de la API con el mensaje del servidor, ya traducido al idioma del
/// usuario: se muestra tal cual.
class ApiException implements Exception {
  ApiException(this.message, {this.status, this.code, this.errors = const {}});

  final String message;
  final int? status;

  /// Código de acceso: app_disabled, sso_required, no_company, company_forbidden.
  final String? code;

  /// Errores por campo (validación).
  final Map<String, List<String>> errors;

  bool get isUnauthenticated => status == 401;

  /// La sesión ya no sirve: token caducado o revocado, o la empresa ha
  /// desactivado la app / el usuario ya no tiene empresa.
  bool get endsSession => status == 401 || code == 'app_disabled' || code == 'no_company';

  String? fieldError(String field) => errors[field]?.firstOrNull;

  @override
  String toString() => message;
}

/// Cliente de la API de Jornia.
///
/// Añade el token a cada petición y convierte los errores en [ApiException].
/// La app nunca envía la empresa (X-Company): el servidor usa la empresa por
/// defecto del usuario.
class ApiClient {
  ApiClient(this._tokens, {Dio? dio, this.onUnauthenticated})
      : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: AppConfig.apiUrl,
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 30),
              headers: {'Accept': 'application/json'},
            )) {
    _dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) async {
      final token = await _tokens.read();
      if (token != null) options.headers['Authorization'] = 'Bearer $token';
      handler.next(options);
    }));
  }

  final Dio _dio;
  final TokenStorage _tokens;

  /// Se llama cuando el servidor dice que el token ya no vale (401).
  final Future<void> Function(ApiException error)? onUnauthenticated;

  Future<Map<String, dynamic>> get(String path, {Map<String, dynamic>? query}) =>
      _send(() => _dio.get(path, queryParameters: query));

  Future<Map<String, dynamic>> post(String path, [Object? data]) => _send(() => _dio.post(path, data: data));

  Future<Map<String, dynamic>> put(String path, [Object? data]) => _send(() => _dio.put(path, data: data));

  Future<Map<String, dynamic>> delete(String path) => _send(() => _dio.delete(path));

  Future<Map<String, dynamic>> _send(Future<Response<dynamic>> Function() request) async {
    try {
      final response = await request();
      final data = response.data;
      return data is Map<String, dynamic> ? data : <String, dynamic>{'data': data};
    } on DioException catch (e) {
      final error = _toApiException(e);
      // En el login un 401/403 es la respuesta a ese intento, no una sesión caducada.
      if (error.endsSession && !e.requestOptions.path.startsWith('/auth/')) await onUnauthenticated?.call(error);
      throw error;
    }
  }

  ApiException _toApiException(DioException e) {
    final response = e.response;

    if (response == null) {
      return ApiException('No hay conexión con Jornia. Comprueba tu conexión a internet e inténtalo de nuevo.');
    }

    final body = response.data;
    final status = response.statusCode;

    if (body is Map) {
      final errors = <String, List<String>>{};
      final raw = body['errors'];
      if (raw is Map) {
        raw.forEach((key, value) {
          errors['$key'] = value is List ? value.map((v) => '$v').toList() : ['$value'];
        });
      }

      return ApiException(
        '${body['message'] ?? 'Ha ocurrido un error. Inténtalo de nuevo.'}',
        status: status,
        code: body['code'] as String?,
        errors: errors,
      );
    }

    if (status == 429) {
      return ApiException('Demasiados intentos. Espera un minuto e inténtalo de nuevo.', status: status);
    }

    return ApiException('Ha ocurrido un error en el servidor ($status). Inténtalo de nuevo más tarde.', status: status);
  }
}
