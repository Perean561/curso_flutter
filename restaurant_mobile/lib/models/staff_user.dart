class StaffUser {
  final String id;
  final String nombre;
  final String apellido;
  final String telefono;
  final String rol;
  final String correoElectronico;

  StaffUser({
    required this.id,
    required this.nombre,
    required this.apellido,
    this.telefono = '',
    required this.rol,
    this.correoElectronico = '',
  });

  factory StaffUser.fromJson(Map<String, dynamic> json) {
    return StaffUser(
      id: json['id'] ?? '',
      nombre: json['nombre'] ?? '',
      apellido: json['apellido'] ?? '',
      telefono: json['telefono'] ?? '',
      rol: json['rol'] ?? 'MESERO',
      correoElectronico: json['correoElectronico'] ?? '',
    );
  }

  String get fullName => '$nombre $apellido'.trim();

  String get displayLabel {
    return fullName.isEmpty ? id : '$fullName ($id)';
  }
}