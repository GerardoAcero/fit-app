class Company {
  final String? id;
  final String nombre;
  final String rfc;
  final String? telefono;
  final String? email;
  final String? direccion;
  final String? representante;
  final bool activa;
  final DateTime? createdAt;

  Company({
    this.id,
    required this.nombre,
    required this.rfc,
    this.telefono,
    this.email,
    this.direccion,
    this.representante,
    this.activa = true,
    this.createdAt,
  });

  factory Company.fromJson(Map<String, dynamic> json) {
    return Company(
      id: json['_id'],
      nombre: json['nombre'] ?? '',
      rfc: json['rfc'] ?? '',
      telefono: json['telefono'],
      email: json['email'],
      direccion: json['direccion'],
      representante: json['representante'],
      activa: json['activa'] ?? true,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'rfc': rfc,
      'telefono': telefono,
      'email': email,
      'direccion': direccion,
      'representante': representante,
    };
  }
}
