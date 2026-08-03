import 'dart:convert';

class User {
  final String id;
  final String email;
  final String nombre;
  final String rol;
  final String? empresaId;
  final String? empresaNombre;

  User({
    required this.id,
    required this.email,
    required this.nombre,
    required this.rol,
    this.empresaId,
    this.empresaNombre,
  });

  factory User.fromJson(dynamic json) {
    if (json is String) {
      json = Map<String, dynamic>.from(jsonDecode(json));
    }
    return User(
      id: json['id'] ?? json['_id'] ?? '',
      email: json['email'] ?? '',
      nombre: json['nombre'] ?? '',
      rol: json['rol'] ?? '',
      empresaId: json['empresaId'],
      empresaNombre: json['empresaNombre'],
    );
  }

  String toJson() => jsonEncode({
    'id': id,
    'email': email,
    'nombre': nombre,
    'rol': rol,
    'empresaId': empresaId,
    'empresaNombre': empresaNombre,
  });

  bool get isAdmin => rol == 'admin';
  bool get isEmpresa => rol == 'empresa';
  bool get isOperador => rol == 'operador';
}
