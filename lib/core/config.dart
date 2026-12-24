import 'dart:io' show Platform;

/// Configuración de la app.
///
/// Por defecto la app usa producción. Para otro servidor, al compilar:
///   flutter run --dart-define=API_URL=local      (servidor local del Mac)
///   flutter run --dart-define=API_URL=https://…/api/v1
/// El servidor local es `php artisan serve --port=8777`: el emulador de Android
/// lo ve en 10.0.2.2 y el simulador de iOS en 127.0.0.1.
class AppConfig {
  static const String productionUrl = 'https://otn.jornia.space/api/v1';
  static const String _fromDefine = String.fromEnvironment('API_URL');

  static String get apiUrl {
    if (_fromDefine == 'local') {
      final host = Platform.isAndroid ? '10.0.2.2' : '127.0.0.1';
      return 'http://$host:8777/api/v1';
    }
    if (_fromDefine.isNotEmpty) return _fromDefine;
    return productionUrl;
  }

  /// Nombre del dispositivo que verá el usuario en «Mis dispositivos».
  static String get deviceName => Platform.isIOS ? 'iPhone' : 'Android';

  static String get platform => Platform.isIOS ? 'ios' : 'android';

  static const String appVersion = '0.1.0';
}
