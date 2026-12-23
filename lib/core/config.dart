import 'dart:io' show Platform;

/// Configuración de la app.
///
/// La URL de la API se elige al compilar:
///   flutter run --dart-define=API_URL=https://otn.jornia.space/api/v1
/// Sin ella se usa el servidor local del Mac (`php artisan serve --port=8777`):
/// el emulador de Android lo ve en 10.0.2.2 y el simulador de iOS en 127.0.0.1.
class AppConfig {
  static const String _fromDefine = String.fromEnvironment('API_URL');

  static String get apiUrl {
    if (_fromDefine.isNotEmpty) return _fromDefine;
    final host = Platform.isAndroid ? '10.0.2.2' : '127.0.0.1';
    return 'http://$host:8777/api/v1';
  }

  /// Nombre del dispositivo que verá el usuario en «Mis dispositivos».
  static String get deviceName => Platform.isIOS ? 'iPhone' : 'Android';

  static String get platform => Platform.isIOS ? 'ios' : 'android';

  static const String appVersion = '0.1.0';
}
