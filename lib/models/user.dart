/// Cuenta / perfil del usuario autenticado.
class User {
  final String id;
  final String email;
  final String? firstName;
  final String? lastName;
  final String? nombre;
  final String? cedula;
  final String? gender;
  final DateTime? birthDate;
  final bool profileCompleted;
  final String? referralMatricula;
  final String? role;
  final Map<String, dynamic> raw;

  User({
    required this.id,
    required this.email,
    this.firstName,
    this.lastName,
    this.nombre,
    this.cedula,
    this.gender,
    this.birthDate,
    this.profileCompleted = false,
    this.referralMatricula,
    this.role,
    this.raw = const {},
  });

  String get displayName {
    if (nombre != null && nombre!.trim().isNotEmpty) return nombre!;
    final full = '${firstName ?? ''} ${lastName ?? ''}'.trim();
    return full.isNotEmpty ? full : email;
  }

  factory User.fromJson(Map<String, dynamic> j) {
    return User(
      id: (j['id'] ?? j['_id'] ?? '').toString(),
      email: (j['email'] ?? '').toString(),
      firstName: j['firstName']?.toString(),
      lastName: j['lastName']?.toString(),
      nombre: j['nombre']?.toString(),
      cedula: j['cedula']?.toString(),
      gender: j['gender']?.toString(),
      birthDate: j['birthDate'] != null
          ? DateTime.tryParse(j['birthDate'].toString())
          : null,
      profileCompleted: j['profileCompleted'] == true,
      referralMatricula: j['referralMatricula']?.toString(),
      role: j['role']?.toString(),
      raw: j,
    );
  }
}
