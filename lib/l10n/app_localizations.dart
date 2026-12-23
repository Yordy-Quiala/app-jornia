import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appName.
  ///
  /// In es, this message translates to:
  /// **'Jornia'**
  String get appName;

  /// No description provided for @loginTitle.
  ///
  /// In es, this message translates to:
  /// **'Accede a tu cuenta'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Ficha, pide ausencias y consulta tus documentos.'**
  String get loginSubtitle;

  /// No description provided for @email.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get email;

  /// No description provided for @password.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get password;

  /// No description provided for @signIn.
  ///
  /// In es, this message translates to:
  /// **'Entrar'**
  String get signIn;

  /// No description provided for @forgotPassword.
  ///
  /// In es, this message translates to:
  /// **'¿Olvidaste tu contraseña?'**
  String get forgotPassword;

  /// No description provided for @forgotPasswordHelp.
  ///
  /// In es, this message translates to:
  /// **'Escribe tu correo arriba y pulsa de nuevo para recibir el enlace.'**
  String get forgotPasswordHelp;

  /// No description provided for @sessionExpired.
  ///
  /// In es, this message translates to:
  /// **'Tu sesión ha caducado. Vuelve a entrar.'**
  String get sessionExpired;

  /// No description provided for @requiredField.
  ///
  /// In es, this message translates to:
  /// **'Este campo es obligatorio.'**
  String get requiredField;

  /// No description provided for @twoFactorTitle.
  ///
  /// In es, this message translates to:
  /// **'Verificación en dos pasos'**
  String get twoFactorTitle;

  /// No description provided for @code.
  ///
  /// In es, this message translates to:
  /// **'Código de 6 dígitos'**
  String get code;

  /// No description provided for @verify.
  ///
  /// In es, this message translates to:
  /// **'Verificar'**
  String get verify;

  /// No description provided for @resendCode.
  ///
  /// In es, this message translates to:
  /// **'Reenviar el código'**
  String get resendCode;

  /// No description provided for @useOtherAccount.
  ///
  /// In es, this message translates to:
  /// **'Usar otra cuenta'**
  String get useOtherAccount;

  /// No description provided for @testCodeHint.
  ///
  /// In es, this message translates to:
  /// **'Código de prueba: {code}'**
  String testCodeHint(String code);

  /// No description provided for @hello.
  ///
  /// In es, this message translates to:
  /// **'Hola, {name}'**
  String hello(String name);

  /// No description provided for @logout.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get logout;

  /// No description provided for @logoutConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Cerrar la sesión en este móvil?'**
  String get logoutConfirm;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @clockOff.
  ///
  /// In es, this message translates to:
  /// **'Sin fichar hoy'**
  String get clockOff;

  /// No description provided for @clockWorking.
  ///
  /// In es, this message translates to:
  /// **'Trabajando desde las {time}'**
  String clockWorking(String time);

  /// No description provided for @clockBreak.
  ///
  /// In es, this message translates to:
  /// **'En pausa desde las {time}'**
  String clockBreak(String time);

  /// No description provided for @clockDone.
  ///
  /// In es, this message translates to:
  /// **'Jornada terminada a las {time}'**
  String clockDone(String time);

  /// No description provided for @clockStale.
  ///
  /// In es, this message translates to:
  /// **'Tienes una entrada abierta desde hace demasiado tiempo. Habla con RRHH.'**
  String get clockStale;

  /// No description provided for @clockIn.
  ///
  /// In es, this message translates to:
  /// **'Fichar entrada'**
  String get clockIn;

  /// No description provided for @resume.
  ///
  /// In es, this message translates to:
  /// **'Volver de la pausa'**
  String get resume;

  /// No description provided for @pause.
  ///
  /// In es, this message translates to:
  /// **'Pausa'**
  String get pause;

  /// No description provided for @clockOut.
  ///
  /// In es, this message translates to:
  /// **'Terminar jornada'**
  String get clockOut;

  /// No description provided for @clockOutConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Terminar la jornada de hoy?'**
  String get clockOutConfirm;

  /// No description provided for @today.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get today;

  /// No description provided for @thisWeek.
  ///
  /// In es, this message translates to:
  /// **'Esta semana'**
  String get thisWeek;

  /// No description provided for @vacation.
  ///
  /// In es, this message translates to:
  /// **'Vacaciones'**
  String get vacation;

  /// No description provided for @vacationAvailable.
  ///
  /// In es, this message translates to:
  /// **'{days} días disponibles'**
  String vacationAvailable(String days);

  /// No description provided for @noEmployeeRecord.
  ///
  /// In es, this message translates to:
  /// **'Tu usuario no tiene ficha de empleado en esta empresa, así que no puedes fichar.'**
  String get noEmployeeRecord;

  /// No description provided for @pendingTitle.
  ///
  /// In es, this message translates to:
  /// **'Por decidir'**
  String get pendingTitle;

  /// No description provided for @pendingLeaves.
  ///
  /// In es, this message translates to:
  /// **'Ausencias por aprobar'**
  String get pendingLeaves;

  /// No description provided for @pendingTimeDays.
  ///
  /// In es, this message translates to:
  /// **'Fichajes por aprobar'**
  String get pendingTimeDays;

  /// No description provided for @pendingMaterial.
  ///
  /// In es, this message translates to:
  /// **'Solicitudes de material'**
  String get pendingMaterial;

  /// No description provided for @hoursMinutes.
  ///
  /// In es, this message translates to:
  /// **'{hours} h {minutes} min'**
  String hoursMinutes(int hours, int minutes);

  /// No description provided for @appDisabledTitle.
  ///
  /// In es, this message translates to:
  /// **'Acceso desde la app no habilitado'**
  String get appDisabledTitle;

  /// No description provided for @appDisabled.
  ///
  /// In es, this message translates to:
  /// **'Tu empresa no tiene habilitado el acceso desde la app. Puedes seguir entrando desde la web; si necesitas usar la app, habla con tu empresa.'**
  String get appDisabled;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
