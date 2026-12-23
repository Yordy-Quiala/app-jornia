// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Jornia';

  @override
  String get loginTitle => 'Accede a tu cuenta';

  @override
  String get loginSubtitle =>
      'Ficha, pide ausencias y consulta tus documentos.';

  @override
  String get email => 'Correo electrónico';

  @override
  String get password => 'Contraseña';

  @override
  String get signIn => 'Entrar';

  @override
  String get forgotPassword => '¿Olvidaste tu contraseña?';

  @override
  String get forgotPasswordHelp =>
      'Escribe tu correo arriba y pulsa de nuevo para recibir el enlace.';

  @override
  String get sessionExpired => 'Tu sesión ha caducado. Vuelve a entrar.';

  @override
  String get requiredField => 'Este campo es obligatorio.';

  @override
  String get twoFactorTitle => 'Verificación en dos pasos';

  @override
  String get code => 'Código de 6 dígitos';

  @override
  String get verify => 'Verificar';

  @override
  String get resendCode => 'Reenviar el código';

  @override
  String get useOtherAccount => 'Usar otra cuenta';

  @override
  String testCodeHint(String code) {
    return 'Código de prueba: $code';
  }

  @override
  String hello(String name) {
    return 'Hola, $name';
  }

  @override
  String get logout => 'Cerrar sesión';

  @override
  String get logoutConfirm => '¿Cerrar la sesión en este móvil?';

  @override
  String get cancel => 'Cancelar';

  @override
  String get retry => 'Reintentar';

  @override
  String get clockOff => 'Sin fichar hoy';

  @override
  String clockWorking(String time) {
    return 'Trabajando desde las $time';
  }

  @override
  String clockBreak(String time) {
    return 'En pausa desde las $time';
  }

  @override
  String clockDone(String time) {
    return 'Jornada terminada a las $time';
  }

  @override
  String get clockStale =>
      'Tienes una entrada abierta desde hace demasiado tiempo. Habla con RRHH.';

  @override
  String get clockIn => 'Fichar entrada';

  @override
  String get resume => 'Volver de la pausa';

  @override
  String get pause => 'Pausa';

  @override
  String get clockOut => 'Terminar jornada';

  @override
  String get clockOutConfirm => '¿Terminar la jornada de hoy?';

  @override
  String get today => 'Hoy';

  @override
  String get thisWeek => 'Esta semana';

  @override
  String get vacation => 'Vacaciones';

  @override
  String vacationAvailable(String days) {
    return '$days días disponibles';
  }

  @override
  String get noEmployeeRecord =>
      'Tu usuario no tiene ficha de empleado en esta empresa, así que no puedes fichar.';

  @override
  String get pendingTitle => 'Por decidir';

  @override
  String get pendingLeaves => 'Ausencias por aprobar';

  @override
  String get pendingTimeDays => 'Fichajes por aprobar';

  @override
  String get pendingMaterial => 'Solicitudes de material';

  @override
  String hoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get appDisabledTitle => 'Acceso desde la app no habilitado';

  @override
  String get appDisabled =>
      'Tu empresa no tiene habilitado el acceso desde la app. Puedes seguir entrando desde la web; si necesitas usar la app, habla con tu empresa.';
}
