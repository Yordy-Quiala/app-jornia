/// Quién es el usuario y qué puede hacer (GET /me).
class Me {
  Me({
    required this.name,
    required this.email,
    required this.companyName,
    required this.roleLabel,
    required this.employeeName,
    required this.permissions,
  });

  factory Me.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>;
    final company = json['company'] as Map<String, dynamic>;
    final employee = json['employee'] as Map<String, dynamic>?;
    final permissions = (json['permissions'] as Map<String, dynamic>? ?? {})
        .map((key, value) => MapEntry(key, value == true));

    return Me(
      name: user['name'] as String,
      email: user['email'] as String,
      companyName: company['name'] as String,
      roleLabel: company['role_label'] as String?,
      employeeName: employee?['full_name'] as String?,
      permissions: permissions,
    );
  }

  final String name;
  final String email;
  final String companyName;
  final String? roleLabel;
  final String? employeeName;
  final Map<String, bool> permissions;

  /// Tiene ficha de empleado: puede fichar.
  bool get canClock => permissions['clock'] ?? false;
  bool get isValidator => permissions['validator'] ?? false;
  bool get seesTeam => permissions['team'] ?? false;
  bool get hasInventory => permissions['inventory'] ?? false;
}
