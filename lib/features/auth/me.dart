/// Quién es el usuario y qué puede hacer (GET /me).
class Me {
  Me({
    required this.name,
    required this.email,
    required this.phone,
    required this.locale,
    required this.companyName,
    required this.roleLabel,
    required this.employee,
    required this.permissions,
  });

  factory Me.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>;
    final company = json['company'] as Map<String, dynamic>;
    final permissions = (json['permissions'] as Map<String, dynamic>? ?? {})
        .map((key, value) => MapEntry(key, value == true));

    return Me(
      name: user['name'] as String,
      email: user['email'] as String,
      phone: user['phone'] as String?,
      locale: user['locale'] as String? ?? 'es',
      companyName: company['name'] as String,
      roleLabel: company['role_label'] as String?,
      employee: json['employee'] as Map<String, dynamic>?,
      permissions: permissions,
    );
  }

  final String name;
  final String email;
  final String? phone;

  /// Idioma del perfil (es / en): el de la app y el de los mensajes del servidor.
  final String locale;
  final String companyName;
  final String? roleLabel;

  /// Ficha de empleado (null si no tiene).
  final Map<String, dynamic>? employee;
  final Map<String, bool> permissions;

  String? get employeeName => employee?['full_name'] as String?;
  String? get jobTitle => employee?['job_title'] as String?;
  String? get department => employee?['department'] as String?;

  String get initials {
    final fromServer = employee?['initials'] as String?;
    if (fromServer != null && fromServer.isNotEmpty) return fromServer;
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).take(2);
    return parts.map((p) => p[0].toUpperCase()).join();
  }

  /// Tiene ficha de empleado: puede fichar.
  bool get canClock => permissions['clock'] ?? false;
  bool get isAdmin => permissions['admin'] ?? false;
  bool get isManager => permissions['manager'] ?? false;
  bool get isValidator => permissions['validator'] ?? false;
  bool get seesTeam => permissions['team'] ?? false;
  bool get seesAccumulatedHours => permissions['accumulated_hours'] ?? false;
  bool get hasInventory => permissions['inventory'] ?? false;
  bool get managesInventory => permissions['inventory_manager'] ?? false;
}
