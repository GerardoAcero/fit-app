class Truck {
  final String? id;
  final String empresaId;
  final String? empresaNombre;
  final String matricula;
  final String tipo;
  final int tonelaje;
  final List<String> tipoCarga;
  final String? marca;
  final String? modelo;
  final int? year;
  final bool activo;

  Truck({
    this.id,
    required this.empresaId,
    this.empresaNombre,
    required this.matricula,
    required this.tipo,
    required this.tonelaje,
    this.tipoCarga = const [],
    this.marca,
    this.modelo,
    this.year,
    this.activo = true,
  });

  factory Truck.fromJson(Map<String, dynamic> json) {
    return Truck(
      id: json['_id'],
      empresaId: json['empresaId'] is Map ? json['empresaId']['_id'] : json['empresaId'],
      empresaNombre: json['empresaId'] is Map ? json['empresaId']['nombre'] : null,
      matricula: json['matricula'] ?? '',
      tipo: json['tipo'] ?? '',
      tonelaje: json['tonelaje'] ?? 0,
      tipoCarga: json['tipoCarga'] != null ? List<String>.from(json['tipoCarga']) : [],
      marca: json['marca'],
      modelo: json['modelo'],
      year: json['year'],
      activo: json['activo'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'empresaId': empresaId,
      'matricula': matricula,
      'tipo': tipo,
      'tonelaje': tonelaje,
      'tipoCarga': tipoCarga,
      'marca': marca,
      'modelo': modelo,
      'year': year,
    };
  }
}
