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

  /// No description provided for @absencesThisMonth.
  ///
  /// In es, this message translates to:
  /// **'Ausencias del mes'**
  String get absencesThisMonth;

  /// No description provided for @absent.
  ///
  /// In es, this message translates to:
  /// **'Ausente'**
  String get absent;

  /// No description provided for @addSegment.
  ///
  /// In es, this message translates to:
  /// **'Añadir tramo'**
  String get addSegment;

  /// No description provided for @approve.
  ///
  /// In es, this message translates to:
  /// **'Aprobar'**
  String get approve;

  /// No description provided for @attachmentHelp.
  ///
  /// In es, this message translates to:
  /// **'PDF, JPG o PNG de hasta 5 MB'**
  String get attachmentHelp;

  /// No description provided for @attachmentOptional.
  ///
  /// In es, this message translates to:
  /// **'Justificante (opcional)'**
  String get attachmentOptional;

  /// No description provided for @available.
  ///
  /// In es, this message translates to:
  /// **'Disponibles'**
  String get available;

  /// No description provided for @awaitingStock.
  ///
  /// In es, this message translates to:
  /// **'Esperando existencias'**
  String get awaitingStock;

  /// No description provided for @breaks.
  ///
  /// In es, this message translates to:
  /// **'Pausas'**
  String get breaks;

  /// No description provided for @calendarCompany.
  ///
  /// In es, this message translates to:
  /// **'Calendario'**
  String get calendarCompany;

  /// No description provided for @calendarTeam.
  ///
  /// In es, this message translates to:
  /// **'Equipo'**
  String get calendarTeam;

  /// No description provided for @cancelLeave.
  ///
  /// In es, this message translates to:
  /// **'Cancelar solicitud'**
  String get cancelLeave;

  /// No description provided for @cancelLeaveConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Cancelar esta solicitud de ausencia?'**
  String get cancelLeaveConfirm;

  /// No description provided for @cancelReasonLabel.
  ///
  /// In es, this message translates to:
  /// **'Motivo de cancelación'**
  String get cancelReasonLabel;

  /// No description provided for @cancelRequest.
  ///
  /// In es, this message translates to:
  /// **'Cancelar solicitud'**
  String get cancelRequest;

  /// No description provided for @cancelRequestConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Cancelar esta solicitud de material?'**
  String get cancelRequestConfirm;

  /// No description provided for @cannotOpenFile.
  ///
  /// In es, this message translates to:
  /// **'No hay ninguna app en el móvil para abrir este archivo.'**
  String get cannotOpenFile;

  /// No description provided for @changePassword.
  ///
  /// In es, this message translates to:
  /// **'Cambiar contraseña'**
  String get changePassword;

  /// No description provided for @changePasswordHelp.
  ///
  /// In es, this message translates to:
  /// **'Al cambiarla se cierran tus demás sesiones, en la app y en la web.'**
  String get changePasswordHelp;

  /// No description provided for @choose.
  ///
  /// In es, this message translates to:
  /// **'Elegir'**
  String get choose;

  /// No description provided for @chooseDates.
  ///
  /// In es, this message translates to:
  /// **'Elige las fechas de la ausencia.'**
  String get chooseDates;

  /// No description provided for @closeSession.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get closeSession;

  /// No description provided for @confidential.
  ///
  /// In es, this message translates to:
  /// **'Confidencial'**
  String get confidential;

  /// No description provided for @confirmPassword.
  ///
  /// In es, this message translates to:
  /// **'Repite la contraseña nueva'**
  String get confirmPassword;

  /// No description provided for @copied.
  ///
  /// In es, this message translates to:
  /// **'Copiado'**
  String get copied;

  /// No description provided for @copy.
  ///
  /// In es, this message translates to:
  /// **'Copiar'**
  String get copy;

  /// No description provided for @corrected.
  ///
  /// In es, this message translates to:
  /// **'Corregido por RRHH'**
  String get corrected;

  /// No description provided for @currentPassword.
  ///
  /// In es, this message translates to:
  /// **'Contraseña actual'**
  String get currentPassword;

  /// No description provided for @currentPasswordForEmail.
  ///
  /// In es, this message translates to:
  /// **'Para cambiar el correo hace falta tu contraseña actual.'**
  String get currentPasswordForEmail;

  /// No description provided for @dailyAverage.
  ///
  /// In es, this message translates to:
  /// **'Media diaria'**
  String get dailyAverage;

  /// No description provided for @date.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get date;

  /// No description provided for @dates.
  ///
  /// In es, this message translates to:
  /// **'Fechas'**
  String get dates;

  /// No description provided for @daysWorked.
  ///
  /// In es, this message translates to:
  /// **'Días trabajados'**
  String get daysWorked;

  /// No description provided for @deductsBalance.
  ///
  /// In es, this message translates to:
  /// **'Descuenta del saldo'**
  String get deductsBalance;

  /// No description provided for @deliveredOn.
  ///
  /// In es, this message translates to:
  /// **'Entregada'**
  String get deliveredOn;

  /// No description provided for @department.
  ///
  /// In es, this message translates to:
  /// **'Departamento'**
  String get department;

  /// No description provided for @downloading.
  ///
  /// In es, this message translates to:
  /// **'Descargando…'**
  String get downloading;

  /// No description provided for @duration.
  ///
  /// In es, this message translates to:
  /// **'Duración'**
  String get duration;

  /// No description provided for @employee.
  ///
  /// In es, this message translates to:
  /// **'Empleado'**
  String get employee;

  /// No description provided for @employeeCode.
  ///
  /// In es, this message translates to:
  /// **'Código'**
  String get employeeCode;

  /// No description provided for @employeeDataHelp.
  ///
  /// In es, this message translates to:
  /// **'Estos datos los gestiona RRHH desde la web.'**
  String get employeeDataHelp;

  /// No description provided for @emptyCatalog.
  ///
  /// In es, this message translates to:
  /// **'No hay material disponible para pedir.'**
  String get emptyCatalog;

  /// No description provided for @endsHalfDay.
  ///
  /// In es, this message translates to:
  /// **'El último día es medio día'**
  String get endsHalfDay;

  /// No description provided for @filterAll.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get filterAll;

  /// No description provided for @firstDayHalf.
  ///
  /// In es, this message translates to:
  /// **'El primer día, solo media jornada'**
  String get firstDayHalf;

  /// No description provided for @halfDay.
  ///
  /// In es, this message translates to:
  /// **'Medio día'**
  String get halfDay;

  /// No description provided for @halfDayOnly.
  ///
  /// In es, this message translates to:
  /// **'Solo media jornada'**
  String get halfDayOnly;

  /// No description provided for @history.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get history;

  /// No description provided for @holiday.
  ///
  /// In es, this message translates to:
  /// **'Festivo'**
  String get holiday;

  /// No description provided for @holidays.
  ///
  /// In es, this message translates to:
  /// **'Festivos'**
  String get holidays;

  /// No description provided for @invalidEmail.
  ///
  /// In es, this message translates to:
  /// **'Escribe un correo válido.'**
  String get invalidEmail;

  /// No description provided for @jobTitle.
  ///
  /// In es, this message translates to:
  /// **'Puesto'**
  String get jobTitle;

  /// No description provided for @language.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get language;

  /// No description provided for @lastDayHalf.
  ///
  /// In es, this message translates to:
  /// **'El último día, solo media jornada'**
  String get lastDayHalf;

  /// No description provided for @leaveDetail.
  ///
  /// In es, this message translates to:
  /// **'Solicitud de ausencia'**
  String get leaveDetail;

  /// No description provided for @leaveType.
  ///
  /// In es, this message translates to:
  /// **'Tipo de ausencia'**
  String get leaveType;

  /// No description provided for @markDelivered.
  ///
  /// In es, this message translates to:
  /// **'Marcar como entregada'**
  String get markDelivered;

  /// No description provided for @markDeliveredConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Marcar esta solicitud como entregada?'**
  String get markDeliveredConfirm;

  /// No description provided for @material.
  ///
  /// In es, this message translates to:
  /// **'Material'**
  String get material;

  /// No description provided for @myDevices.
  ///
  /// In es, this message translates to:
  /// **'Mis dispositivos'**
  String get myDevices;

  /// No description provided for @myEquipment.
  ///
  /// In es, this message translates to:
  /// **'Equipos asignados'**
  String get myEquipment;

  /// No description provided for @myRequests.
  ///
  /// In es, this message translates to:
  /// **'Mis solicitudes'**
  String get myRequests;

  /// No description provided for @name.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get name;

  /// No description provided for @navAccount.
  ///
  /// In es, this message translates to:
  /// **'Cuenta'**
  String get navAccount;

  /// No description provided for @navCalendar.
  ///
  /// In es, this message translates to:
  /// **'Calendario'**
  String get navCalendar;

  /// No description provided for @navDocuments.
  ///
  /// In es, this message translates to:
  /// **'Documentos'**
  String get navDocuments;

  /// No description provided for @navEmployees.
  ///
  /// In es, this message translates to:
  /// **'Empleados'**
  String get navEmployees;

  /// No description provided for @navHome.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get navHome;

  /// No description provided for @navLeaves.
  ///
  /// In es, this message translates to:
  /// **'Ausencias'**
  String get navLeaves;

  /// No description provided for @navManagement.
  ///
  /// In es, this message translates to:
  /// **'Gestión'**
  String get navManagement;

  /// No description provided for @navMaterial.
  ///
  /// In es, this message translates to:
  /// **'Mi material'**
  String get navMaterial;

  /// No description provided for @navMaterialInbox.
  ///
  /// In es, this message translates to:
  /// **'Solicitudes de material'**
  String get navMaterialInbox;

  /// No description provided for @navProfile.
  ///
  /// In es, this message translates to:
  /// **'Mi perfil'**
  String get navProfile;

  /// No description provided for @navTeam.
  ///
  /// In es, this message translates to:
  /// **'Equipo hoy'**
  String get navTeam;

  /// No description provided for @navTime.
  ///
  /// In es, this message translates to:
  /// **'Fichaje'**
  String get navTime;

  /// No description provided for @navTimeApprovals.
  ///
  /// In es, this message translates to:
  /// **'Fichajes por aprobar'**
  String get navTimeApprovals;

  /// No description provided for @newEndDate.
  ///
  /// In es, this message translates to:
  /// **'Nuevo último día'**
  String get newEndDate;

  /// No description provided for @newPassword.
  ///
  /// In es, this message translates to:
  /// **'Contraseña nueva'**
  String get newPassword;

  /// No description provided for @noAbsencesThisMonth.
  ///
  /// In es, this message translates to:
  /// **'No hay ausencias este mes.'**
  String get noAbsencesThisMonth;

  /// No description provided for @noDaysInMonth.
  ///
  /// In es, this message translates to:
  /// **'No hay fichajes en este mes.'**
  String get noDaysInMonth;

  /// No description provided for @noDocuments.
  ///
  /// In es, this message translates to:
  /// **'Todavía no tienes documentos.'**
  String get noDocuments;

  /// No description provided for @noEntriesToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy aún no has fichado.'**
  String get noEntriesToday;

  /// No description provided for @noEquipment.
  ///
  /// In es, this message translates to:
  /// **'No tienes equipos asignados.'**
  String get noEquipment;

  /// No description provided for @noLeaves.
  ///
  /// In es, this message translates to:
  /// **'No hay solicitudes.'**
  String get noLeaves;

  /// No description provided for @noMaterialRequests.
  ///
  /// In es, this message translates to:
  /// **'No hay solicitudes de material.'**
  String get noMaterialRequests;

  /// No description provided for @noRecentDays.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay días registrados.'**
  String get noRecentDays;

  /// No description provided for @noResults.
  ///
  /// In es, this message translates to:
  /// **'No hay resultados.'**
  String get noResults;

  /// No description provided for @notes.
  ///
  /// In es, this message translates to:
  /// **'Notas'**
  String get notes;

  /// No description provided for @nothingToApprove.
  ///
  /// In es, this message translates to:
  /// **'No hay nada pendiente de aprobar.'**
  String get nothingToApprove;

  /// No description provided for @now.
  ///
  /// In es, this message translates to:
  /// **'ahora'**
  String get now;

  /// No description provided for @openRequests.
  ///
  /// In es, this message translates to:
  /// **'Ya solicitadas'**
  String get openRequests;

  /// No description provided for @outOfStock.
  ///
  /// In es, this message translates to:
  /// **'Sin stock'**
  String get outOfStock;

  /// No description provided for @overtime.
  ///
  /// In es, this message translates to:
  /// **'Horas extra'**
  String get overtime;

  /// No description provided for @passwordsDontMatch.
  ///
  /// In es, this message translates to:
  /// **'Las contraseñas no coinciden.'**
  String get passwordsDontMatch;

  /// No description provided for @pending.
  ///
  /// In es, this message translates to:
  /// **'Pendientes'**
  String get pending;

  /// No description provided for @pendingApproval.
  ///
  /// In es, this message translates to:
  /// **'Pendiente de aprobar'**
  String get pendingApproval;

  /// No description provided for @personalData.
  ///
  /// In es, this message translates to:
  /// **'Datos personales'**
  String get personalData;

  /// No description provided for @phone.
  ///
  /// In es, this message translates to:
  /// **'Teléfono'**
  String get phone;

  /// No description provided for @quantity.
  ///
  /// In es, this message translates to:
  /// **'Cantidad'**
  String get quantity;

  /// No description provided for @quickActions.
  ///
  /// In es, this message translates to:
  /// **'Accesos rápidos'**
  String get quickActions;

  /// No description provided for @reason.
  ///
  /// In es, this message translates to:
  /// **'Motivo'**
  String get reason;

  /// No description provided for @reasonOptional.
  ///
  /// In es, this message translates to:
  /// **'Motivo (opcional)'**
  String get reasonOptional;

  /// No description provided for @recentDays.
  ///
  /// In es, this message translates to:
  /// **'Últimos días'**
  String get recentDays;

  /// No description provided for @registerDay.
  ///
  /// In es, this message translates to:
  /// **'Registrar día'**
  String get registerDay;

  /// No description provided for @registerDayHelp.
  ///
  /// In es, this message translates to:
  /// **'Registra un día completo que no fichaste a tiempo. Quedará pendiente de aprobar.'**
  String get registerDayHelp;

  /// No description provided for @reject.
  ///
  /// In es, this message translates to:
  /// **'Rechazar'**
  String get reject;

  /// No description provided for @rejectDay.
  ///
  /// In es, this message translates to:
  /// **'Rechazar día'**
  String get rejectDay;

  /// No description provided for @rejectReason.
  ///
  /// In es, this message translates to:
  /// **'Motivo del rechazo'**
  String get rejectReason;

  /// No description provided for @remove.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get remove;

  /// No description provided for @replaceAttachment.
  ///
  /// In es, this message translates to:
  /// **'Cambiar justificante'**
  String get replaceAttachment;

  /// No description provided for @requestLeave.
  ///
  /// In es, this message translates to:
  /// **'Solicitar ausencia'**
  String get requestLeave;

  /// No description provided for @requestMaterial.
  ///
  /// In es, this message translates to:
  /// **'Pedir material'**
  String get requestMaterial;

  /// No description provided for @requestedOn.
  ///
  /// In es, this message translates to:
  /// **'Solicitada'**
  String get requestedOn;

  /// No description provided for @requiresApproval.
  ///
  /// In es, this message translates to:
  /// **'Requiere aprobación'**
  String get requiresApproval;

  /// No description provided for @reviewNote.
  ///
  /// In es, this message translates to:
  /// **'Nota de revisión'**
  String get reviewNote;

  /// No description provided for @reviewNoteOptional.
  ///
  /// In es, this message translates to:
  /// **'Nota (opcional)'**
  String get reviewNoteOptional;

  /// No description provided for @reviewedBy.
  ///
  /// In es, this message translates to:
  /// **'Revisada por'**
  String get reviewedBy;

  /// No description provided for @reviewedOn.
  ///
  /// In es, this message translates to:
  /// **'Revisada'**
  String get reviewedOn;

  /// No description provided for @saveChanges.
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios'**
  String get saveChanges;

  /// No description provided for @searchDocuments.
  ///
  /// In es, this message translates to:
  /// **'Buscar documentos'**
  String get searchDocuments;

  /// No description provided for @searchPeople.
  ///
  /// In es, this message translates to:
  /// **'Buscar personas'**
  String get searchPeople;

  /// No description provided for @seeAll.
  ///
  /// In es, this message translates to:
  /// **'Ver todas'**
  String get seeAll;

  /// No description provided for @segmentBreak.
  ///
  /// In es, this message translates to:
  /// **'Descanso'**
  String get segmentBreak;

  /// No description provided for @segmentWork.
  ///
  /// In es, this message translates to:
  /// **'Trabajo'**
  String get segmentWork;

  /// No description provided for @segments.
  ///
  /// In es, this message translates to:
  /// **'Tramos'**
  String get segments;

  /// No description provided for @send.
  ///
  /// In es, this message translates to:
  /// **'Enviar'**
  String get send;

  /// No description provided for @severalDays.
  ///
  /// In es, this message translates to:
  /// **'Varios días'**
  String get severalDays;

  /// No description provided for @shorten.
  ///
  /// In es, this message translates to:
  /// **'Acortar ausencia'**
  String get shorten;

  /// No description provided for @startsHalfDay.
  ///
  /// In es, this message translates to:
  /// **'El primer día es medio día'**
  String get startsHalfDay;

  /// No description provided for @status.
  ///
  /// In es, this message translates to:
  /// **'Estado'**
  String get status;

  /// No description provided for @statusApproved.
  ///
  /// In es, this message translates to:
  /// **'Aprobadas'**
  String get statusApproved;

  /// No description provided for @statusCancelled.
  ///
  /// In es, this message translates to:
  /// **'Canceladas'**
  String get statusCancelled;

  /// No description provided for @statusPending.
  ///
  /// In es, this message translates to:
  /// **'Pendientes'**
  String get statusPending;

  /// No description provided for @statusRejected.
  ///
  /// In es, this message translates to:
  /// **'Rechazadas'**
  String get statusRejected;

  /// No description provided for @teamAbsent.
  ///
  /// In es, this message translates to:
  /// **'Ausentes'**
  String get teamAbsent;

  /// No description provided for @teamDone.
  ///
  /// In es, this message translates to:
  /// **'Han terminado'**
  String get teamDone;

  /// No description provided for @teamNotClocked.
  ///
  /// In es, this message translates to:
  /// **'Sin fichar'**
  String get teamNotClocked;

  /// No description provided for @teamWorking.
  ///
  /// In es, this message translates to:
  /// **'Trabajando'**
  String get teamWorking;

  /// No description provided for @thisDevice.
  ///
  /// In es, this message translates to:
  /// **'Este dispositivo'**
  String get thisDevice;

  /// No description provided for @thisMonth.
  ///
  /// In es, this message translates to:
  /// **'Este mes'**
  String get thisMonth;

  /// No description provided for @timeRange.
  ///
  /// In es, this message translates to:
  /// **'Horario'**
  String get timeRange;

  /// No description provided for @todayEntries.
  ///
  /// In es, this message translates to:
  /// **'Registros de hoy'**
  String get todayEntries;

  /// No description provided for @total.
  ///
  /// In es, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @unitDays.
  ///
  /// In es, this message translates to:
  /// **'días'**
  String get unitDays;

  /// No description provided for @unitHours.
  ///
  /// In es, this message translates to:
  /// **'horas'**
  String get unitHours;

  /// No description provided for @until.
  ///
  /// In es, this message translates to:
  /// **'Hasta'**
  String get until;

  /// No description provided for @upcomingLeaves.
  ///
  /// In es, this message translates to:
  /// **'Próximas ausencias'**
  String get upcomingLeaves;

  /// No description provided for @updatePassword.
  ///
  /// In es, this message translates to:
  /// **'Actualizar contraseña'**
  String get updatePassword;

  /// No description provided for @uploadAttachment.
  ///
  /// In es, this message translates to:
  /// **'Subir justificante'**
  String get uploadAttachment;

  /// No description provided for @used.
  ///
  /// In es, this message translates to:
  /// **'Usados'**
  String get used;

  /// No description provided for @viewAttachment.
  ///
  /// In es, this message translates to:
  /// **'Ver justificante'**
  String get viewAttachment;

  /// No description provided for @viewTimeHistory.
  ///
  /// In es, this message translates to:
  /// **'Ver fichajes'**
  String get viewTimeHistory;

  /// No description provided for @voidRequest.
  ///
  /// In es, this message translates to:
  /// **'Anular'**
  String get voidRequest;

  /// No description provided for @voidRequestConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Anular esta solicitud? Se devolverá el stock.'**
  String get voidRequestConfirm;

  /// No description provided for @workdaysOnly.
  ///
  /// In es, this message translates to:
  /// **'Solo días laborables'**
  String get workdaysOnly;

  /// No description provided for @worked.
  ///
  /// In es, this message translates to:
  /// **'Trabajado'**
  String get worked;

  /// No description provided for @availableBalance.
  ///
  /// In es, this message translates to:
  /// **'Disponible: {value} {unit}'**
  String availableBalance(String value, String unit);

  /// No description provided for @balancesOf.
  ///
  /// In es, this message translates to:
  /// **'Mis saldos {year}'**
  String balancesOf(String year);

  /// No description provided for @breakOf.
  ///
  /// In es, this message translates to:
  /// **'Pausa: {duration}'**
  String breakOf(String duration);

  /// No description provided for @carriedOver.
  ///
  /// In es, this message translates to:
  /// **'Incluye {days} días traspasados de {year}'**
  String carriedOver(String days, String year);

  /// No description provided for @closeSessionConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Cerrar la sesión en «{name}»?'**
  String closeSessionConfirm(String name);

  /// No description provided for @daysCount.
  ///
  /// In es, this message translates to:
  /// **'{count} d'**
  String daysCount(String count);

  /// No description provided for @hoursCount.
  ///
  /// In es, this message translates to:
  /// **'{count} h'**
  String hoursCount(String count);

  /// No description provided for @expiredOn.
  ///
  /// In es, this message translates to:
  /// **'Caducó el {date}'**
  String expiredOn(String date);

  /// No description provided for @expiresOn.
  ///
  /// In es, this message translates to:
  /// **'Caduca el {date}'**
  String expiresOn(String date);

  /// No description provided for @inStock.
  ///
  /// In es, this message translates to:
  /// **'{count} en stock'**
  String inStock(int count);

  /// No description provided for @lastUsed.
  ///
  /// In es, this message translates to:
  /// **'Último uso: {when}'**
  String lastUsed(String when);

  /// No description provided for @minLength.
  ///
  /// In es, this message translates to:
  /// **'Escribe al menos {count} caracteres.'**
  String minLength(int count);

  /// No description provided for @quantityShort.
  ///
  /// In es, this message translates to:
  /// **'Cantidad: {count}'**
  String quantityShort(int count);

  /// No description provided for @totalWorked.
  ///
  /// In es, this message translates to:
  /// **'Total: {duration}'**
  String totalWorked(String duration);

  /// No description provided for @usedNoLimit.
  ///
  /// In es, this message translates to:
  /// **'{used} {unit} usados'**
  String usedNoLimit(String used, String unit);

  /// No description provided for @usedOfTotal.
  ///
  /// In es, this message translates to:
  /// **'{used} de {total} {unit}'**
  String usedOfTotal(String used, String total, String unit);

  /// No description provided for @vacationUsedOf.
  ///
  /// In es, this message translates to:
  /// **'{used} de {total} días usados · {pending} pendientes de aprobar'**
  String vacationUsedOf(String used, String total, String pending);

  /// No description provided for @filterEveryone.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get filterEveryone;

  /// No description provided for @vacationBalanceOf.
  ///
  /// In es, this message translates to:
  /// **'Saldo de vacaciones {year}'**
  String vacationBalanceOf(String year);

  /// No description provided for @locationTitle.
  ///
  /// In es, this message translates to:
  /// **'Ubicación'**
  String get locationTitle;

  /// No description provided for @locationServiceDisabled.
  ///
  /// In es, this message translates to:
  /// **'La ubicación del móvil está desactivada.'**
  String get locationServiceDisabled;

  /// No description provided for @locationDenied.
  ///
  /// In es, this message translates to:
  /// **'Jornia no tiene permiso para usar tu ubicación.'**
  String get locationDenied;

  /// No description provided for @locationUnavailable.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido obtener tu ubicación.'**
  String get locationUnavailable;

  /// No description provided for @locationClockAnyway.
  ///
  /// In es, this message translates to:
  /// **'Tu empresa pide fichar en el centro de trabajo. Si fichas sin ubicación, el fichaje quedará marcado como fuera del centro.'**
  String get locationClockAnyway;

  /// No description provided for @locationClockAnywayButton.
  ///
  /// In es, this message translates to:
  /// **'Fichar igualmente'**
  String get locationClockAnywayButton;

  /// No description provided for @locationOpenSettings.
  ///
  /// In es, this message translates to:
  /// **'Abrir ajustes'**
  String get locationOpenSettings;

  /// No description provided for @locationRequired.
  ///
  /// In es, this message translates to:
  /// **'Se enviará tu ubicación al fichar.'**
  String get locationRequired;

  /// No description provided for @locationRequiredAt.
  ///
  /// In es, this message translates to:
  /// **'Se enviará tu ubicación al fichar ({name}).'**
  String locationRequiredAt(String name);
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
