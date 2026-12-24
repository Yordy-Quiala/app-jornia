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

  @override
  String get absencesThisMonth => 'Ausencias del mes';

  @override
  String get absent => 'Ausente';

  @override
  String get addSegment => 'Añadir tramo';

  @override
  String get approve => 'Aprobar';

  @override
  String get attachmentHelp => 'PDF, JPG o PNG de hasta 5 MB';

  @override
  String get attachmentOptional => 'Justificante (opcional)';

  @override
  String get available => 'Disponibles';

  @override
  String get awaitingStock => 'Esperando existencias';

  @override
  String get breaks => 'Pausas';

  @override
  String get calendarCompany => 'Calendario';

  @override
  String get calendarTeam => 'Equipo';

  @override
  String get cancelLeave => 'Cancelar solicitud';

  @override
  String get cancelLeaveConfirm => '¿Cancelar esta solicitud de ausencia?';

  @override
  String get cancelReasonLabel => 'Motivo de cancelación';

  @override
  String get cancelRequest => 'Cancelar solicitud';

  @override
  String get cancelRequestConfirm => '¿Cancelar esta solicitud de material?';

  @override
  String get cannotOpenFile =>
      'No hay ninguna app en el móvil para abrir este archivo.';

  @override
  String get changePassword => 'Cambiar contraseña';

  @override
  String get changePasswordHelp =>
      'Al cambiarla se cierran tus demás sesiones, en la app y en la web.';

  @override
  String get choose => 'Elegir';

  @override
  String get chooseDates => 'Elige las fechas de la ausencia.';

  @override
  String get closeSession => 'Cerrar sesión';

  @override
  String get confidential => 'Confidencial';

  @override
  String get confirmPassword => 'Repite la contraseña nueva';

  @override
  String get copied => 'Copiado';

  @override
  String get copy => 'Copiar';

  @override
  String get corrected => 'Corregido por RRHH';

  @override
  String get currentPassword => 'Contraseña actual';

  @override
  String get currentPasswordForEmail =>
      'Para cambiar el correo hace falta tu contraseña actual.';

  @override
  String get dailyAverage => 'Media diaria';

  @override
  String get date => 'Fecha';

  @override
  String get dates => 'Fechas';

  @override
  String get daysWorked => 'Días trabajados';

  @override
  String get deductsBalance => 'Descuenta del saldo';

  @override
  String get deliveredOn => 'Entregada';

  @override
  String get department => 'Departamento';

  @override
  String get downloading => 'Descargando…';

  @override
  String get duration => 'Duración';

  @override
  String get employee => 'Empleado';

  @override
  String get employeeCode => 'Código';

  @override
  String get employeeDataHelp => 'Estos datos los gestiona RRHH desde la web.';

  @override
  String get emptyCatalog => 'No hay material disponible para pedir.';

  @override
  String get endsHalfDay => 'El último día es medio día';

  @override
  String get filterAll => 'Todas';

  @override
  String get firstDayHalf => 'El primer día, solo media jornada';

  @override
  String get halfDay => 'Medio día';

  @override
  String get halfDayOnly => 'Solo media jornada';

  @override
  String get history => 'Historial';

  @override
  String get holiday => 'Festivo';

  @override
  String get holidays => 'Festivos';

  @override
  String get invalidEmail => 'Escribe un correo válido.';

  @override
  String get jobTitle => 'Puesto';

  @override
  String get language => 'Idioma';

  @override
  String get lastDayHalf => 'El último día, solo media jornada';

  @override
  String get leaveDetail => 'Solicitud de ausencia';

  @override
  String get leaveType => 'Tipo de ausencia';

  @override
  String get markDelivered => 'Marcar como entregada';

  @override
  String get markDeliveredConfirm => '¿Marcar esta solicitud como entregada?';

  @override
  String get material => 'Material';

  @override
  String get myDevices => 'Mis dispositivos';

  @override
  String get myEquipment => 'Equipos asignados';

  @override
  String get myRequests => 'Mis solicitudes';

  @override
  String get name => 'Nombre';

  @override
  String get navAccount => 'Cuenta';

  @override
  String get navCalendar => 'Calendario';

  @override
  String get navDocuments => 'Documentos';

  @override
  String get navEmployees => 'Empleados';

  @override
  String get navHome => 'Inicio';

  @override
  String get navLeaves => 'Ausencias';

  @override
  String get navManagement => 'Gestión';

  @override
  String get navMaterial => 'Mi material';

  @override
  String get navMaterialInbox => 'Solicitudes de material';

  @override
  String get navProfile => 'Mi perfil';

  @override
  String get navTeam => 'Equipo hoy';

  @override
  String get navTime => 'Fichaje';

  @override
  String get navTimeApprovals => 'Fichajes por aprobar';

  @override
  String get newEndDate => 'Nuevo último día';

  @override
  String get newPassword => 'Contraseña nueva';

  @override
  String get noAbsencesThisMonth => 'No hay ausencias este mes.';

  @override
  String get noDaysInMonth => 'No hay fichajes en este mes.';

  @override
  String get noDocuments => 'Todavía no tienes documentos.';

  @override
  String get noEntriesToday => 'Hoy aún no has fichado.';

  @override
  String get noEquipment => 'No tienes equipos asignados.';

  @override
  String get noLeaves => 'No hay solicitudes.';

  @override
  String get noMaterialRequests => 'No hay solicitudes de material.';

  @override
  String get noRecentDays => 'Aún no hay días registrados.';

  @override
  String get noResults => 'No hay resultados.';

  @override
  String get notes => 'Notas';

  @override
  String get nothingToApprove => 'No hay nada pendiente de aprobar.';

  @override
  String get now => 'ahora';

  @override
  String get openRequests => 'Ya solicitadas';

  @override
  String get outOfStock => 'Sin stock';

  @override
  String get overtime => 'Horas extra';

  @override
  String get passwordsDontMatch => 'Las contraseñas no coinciden.';

  @override
  String get pending => 'Pendientes';

  @override
  String get pendingApproval => 'Pendiente de aprobar';

  @override
  String get personalData => 'Datos personales';

  @override
  String get phone => 'Teléfono';

  @override
  String get quantity => 'Cantidad';

  @override
  String get quickActions => 'Accesos rápidos';

  @override
  String get reason => 'Motivo';

  @override
  String get reasonOptional => 'Motivo (opcional)';

  @override
  String get recentDays => 'Últimos días';

  @override
  String get registerDay => 'Registrar día';

  @override
  String get registerDayHelp =>
      'Registra un día completo que no fichaste a tiempo. Quedará pendiente de aprobar.';

  @override
  String get reject => 'Rechazar';

  @override
  String get rejectDay => 'Rechazar día';

  @override
  String get rejectReason => 'Motivo del rechazo';

  @override
  String get remove => 'Quitar';

  @override
  String get replaceAttachment => 'Cambiar justificante';

  @override
  String get requestLeave => 'Solicitar ausencia';

  @override
  String get requestMaterial => 'Pedir material';

  @override
  String get requestedOn => 'Solicitada';

  @override
  String get requiresApproval => 'Requiere aprobación';

  @override
  String get reviewNote => 'Nota de revisión';

  @override
  String get reviewNoteOptional => 'Nota (opcional)';

  @override
  String get reviewedBy => 'Revisada por';

  @override
  String get reviewedOn => 'Revisada';

  @override
  String get saveChanges => 'Guardar cambios';

  @override
  String get searchDocuments => 'Buscar documentos';

  @override
  String get searchPeople => 'Buscar personas';

  @override
  String get seeAll => 'Ver todas';

  @override
  String get segmentBreak => 'Descanso';

  @override
  String get segmentWork => 'Trabajo';

  @override
  String get segments => 'Tramos';

  @override
  String get send => 'Enviar';

  @override
  String get severalDays => 'Varios días';

  @override
  String get shorten => 'Acortar ausencia';

  @override
  String get startsHalfDay => 'El primer día es medio día';

  @override
  String get status => 'Estado';

  @override
  String get statusApproved => 'Aprobadas';

  @override
  String get statusCancelled => 'Canceladas';

  @override
  String get statusPending => 'Pendientes';

  @override
  String get statusRejected => 'Rechazadas';

  @override
  String get teamAbsent => 'Ausentes';

  @override
  String get teamDone => 'Han terminado';

  @override
  String get teamNotClocked => 'Sin fichar';

  @override
  String get teamWorking => 'Trabajando';

  @override
  String get thisDevice => 'Este dispositivo';

  @override
  String get thisMonth => 'Este mes';

  @override
  String get timeRange => 'Horario';

  @override
  String get todayEntries => 'Registros de hoy';

  @override
  String get total => 'Total';

  @override
  String get unitDays => 'días';

  @override
  String get unitHours => 'horas';

  @override
  String get until => 'Hasta';

  @override
  String get upcomingLeaves => 'Próximas ausencias';

  @override
  String get updatePassword => 'Actualizar contraseña';

  @override
  String get uploadAttachment => 'Subir justificante';

  @override
  String get used => 'Usados';

  @override
  String get viewAttachment => 'Ver justificante';

  @override
  String get viewTimeHistory => 'Ver fichajes';

  @override
  String get voidRequest => 'Anular';

  @override
  String get voidRequestConfirm =>
      '¿Anular esta solicitud? Se devolverá el stock.';

  @override
  String get workdaysOnly => 'Solo días laborables';

  @override
  String get worked => 'Trabajado';

  @override
  String availableBalance(String value, String unit) {
    return 'Disponible: $value $unit';
  }

  @override
  String balancesOf(String year) {
    return 'Mis saldos $year';
  }

  @override
  String breakOf(String duration) {
    return 'Pausa: $duration';
  }

  @override
  String carriedOver(String days, String year) {
    return 'Incluye $days días traspasados de $year';
  }

  @override
  String closeSessionConfirm(String name) {
    return '¿Cerrar la sesión en «$name»?';
  }

  @override
  String daysCount(String count) {
    return '$count d';
  }

  @override
  String hoursCount(String count) {
    return '$count h';
  }

  @override
  String expiredOn(String date) {
    return 'Caducó el $date';
  }

  @override
  String expiresOn(String date) {
    return 'Caduca el $date';
  }

  @override
  String inStock(int count) {
    return '$count en stock';
  }

  @override
  String lastUsed(String when) {
    return 'Último uso: $when';
  }

  @override
  String minLength(int count) {
    return 'Escribe al menos $count caracteres.';
  }

  @override
  String quantityShort(int count) {
    return 'Cantidad: $count';
  }

  @override
  String totalWorked(String duration) {
    return 'Total: $duration';
  }

  @override
  String usedNoLimit(String used, String unit) {
    return '$used $unit usados';
  }

  @override
  String usedOfTotal(String used, String total, String unit) {
    return '$used de $total $unit';
  }

  @override
  String vacationUsedOf(String used, String total, String pending) {
    return '$used de $total días usados · $pending pendientes de aprobar';
  }

  @override
  String get filterEveryone => 'Todos';

  @override
  String vacationBalanceOf(String year) {
    return 'Saldo de vacaciones $year';
  }

  @override
  String get locationTitle => 'Ubicación';

  @override
  String get locationServiceDisabled =>
      'La ubicación del móvil está desactivada.';

  @override
  String get locationDenied =>
      'Jornia no tiene permiso para usar tu ubicación.';

  @override
  String get locationUnavailable => 'No se ha podido obtener tu ubicación.';

  @override
  String get locationClockAnyway =>
      'Tu empresa pide fichar en el centro de trabajo. Si fichas sin ubicación, el fichaje quedará marcado como fuera del centro.';

  @override
  String get locationClockAnywayButton => 'Fichar igualmente';

  @override
  String get locationOpenSettings => 'Abrir ajustes';

  @override
  String get locationRequired => 'Se enviará tu ubicación al fichar.';

  @override
  String locationRequiredAt(String name) {
    return 'Se enviará tu ubicación al fichar ($name).';
  }
}
