class Operator {
  final String? id;
  final String empresaId;
  final String? empresaNombre;
  final String nombre;
  final String licencia;
  final String? telefono;
  final String? email;
  final bool activo;

  Operator({
    this.id,
    required this.empresaId,
    this.empresaNombre,
    required this.nombre,
    required this.licencia,
    this.telefono,
    this.email,
    this.activo = true,
  });

  factory Operator.fromJson(Map<String, dynamic> json) {
    return Operator(
      id: json['_id'],
      empresaId: json['empresaId'] is Map ? json['empresaId']['_id'] : json['empresaId'],
      empresaNombre: json['empresaId'] is Map ? json['empresaId']['nombre'] : null,
      nombre: json['nombre'] ?? '',
      licencia: json['licencia'] ?? '',
      telefono: json['telefono'],
      email: json['email'],
      activo: json['activo'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'empresaId': empresaId,
      'nombre': nombre,
      'licencia': licencia,
      'telefono': telefono,
      'email': email,
    };
  }
}
