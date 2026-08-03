class Entry {
  final String? id;
  final String empresaId;
  final String? empresaNombre;
  final String truckId;
  final String? truckMatricula;
  final String? truckTipo;
  final int? truckTonelaje;
  final String operatorId;
  final String? operatorNombre;
  final String tipoGrano;
  final String tipoManiobra;
  final double tonelajeEstimado;
  final String? numeroGuia;
  final DateTime? horaEntradaFabrica;
  final DateTime? horaEntradaBascula;
  final DateTime? horaCarga;
  final DateTime? horaSalidaBascula;
  final DateTime? horaSalida;
  final double? pesoEntrada;
  final double? pesoSalida;
  final double? pesoNeto;
  final String estado;
  final String? observaciones;
  final String? creadoPorNombre;
  final String? aprobadoPorNombre;
  final DateTime? aprobadoEn;
  final String? motivoRechazo;
  final String? syncId;
  final bool sincronizado;
  final DateTime? createdAt;

  Entry({
    this.id,
    required this.empresaId,
    this.empresaNombre,
    required this.truckId,
    this.truckMatricula,
    this.truckTipo,
    this.truckTonelaje,
    required this.operatorId,
    this.operatorNombre,
    required this.tipoGrano,
    required this.tipoManiobra,
    required this.tonelajeEstimado,
    this.numeroGuia,
    this.horaEntradaFabrica,
    this.horaEntradaBascula,
    this.horaCarga,
    this.horaSalidaBascula,
    this.horaSalida,
    this.pesoEntrada,
    this.pesoSalida,
    this.pesoNeto,
    this.estado = 'pendiente',
    this.observaciones,
    this.creadoPorNombre,
    this.aprobadoPorNombre,
    this.aprobadoEn,
    this.motivoRechazo,
    this.syncId,
    this.sincronizado = true,
    this.createdAt,
  });

  factory Entry.fromJson(Map<String, dynamic> json) {
    return Entry(
      id: json['_id'],
      empresaId: json['empresaId'] is Map ? json['empresaId']['_id'] : json['empresaId'],
      empresaNombre: json['empresaId'] is Map ? json['empresaId']['nombre'] : null,
      truckId: json['truckId'] is Map ? json['truckId']['_id'] : json['truckId'],
      truckMatricula: json['truckId'] is Map ? json['truckId']['matricula'] : null,
      truckTipo: json['truckId'] is Map ? json['truckId']['tipo'] : null,
      truckTonelaje: json['truckId'] is Map ? json['truckId']['tonelaje'] : null,
      operatorId: json['operatorId'] is Map ? json['operatorId']['_id'] : json['operatorId'],
      operatorNombre: json['operatorId'] is Map ? json['operatorId']['nombre'] : null,
      tipoGrano: json['tipoGrano'] ?? '',
      tipoManiobra: json['tipoManiobra'] ?? '',
      tonelajeEstimado: (json['tonelajeEstimado'] ?? 0).toDouble(),
      numeroGuia: json['numeroGuia'],
      horaEntradaFabrica: json['horaEntradaFabrica'] != null ? DateTime.parse(json['horaEntradaFabrica']) : null,
      horaEntradaBascula: json['horaEntradaBascula'] != null ? DateTime.parse(json['horaEntradaBascula']) : null,
      horaCarga: json['horaCarga'] != null ? DateTime.parse(json['horaCarga']) : null,
      horaSalidaBascula: json['horaSalidaBascula'] != null ? DateTime.parse(json['horaSalidaBascula']) : null,
      horaSalida: json['horaSalida'] != null ? DateTime.parse(json['horaSalida']) : null,
      pesoEntrada: json['pesoEntrada']?.toDouble(),
      pesoSalida: json['pesoSalida']?.toDouble(),
      pesoNeto: json['pesoNeto']?.toDouble(),
      estado: json['estado'] ?? 'pendiente',
      observaciones: json['observaciones'],
      creadoPorNombre: json['creadoPor'] is Map ? json['creadoPor']['nombre'] : null,
      aprobadoPorNombre: json['aprobadoPor'] is Map ? json['aprobadoPor']['nombre'] : null,
      aprobadoEn: json['aprobadoEn'] != null ? DateTime.parse(json['aprobadoEn']) : null,
      motivoRechazo: json['motivoRechazo'],
      syncId: json['syncId'],
      sincronizado: json['sincronizado'] ?? true,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) '_id': id,
      'empresaId': empresaId,
      'truckId': truckId,
      'operatorId': operatorId,
      'tipoGrano': tipoGrano,
      'tipoManiobra': tipoManiobra,
      'tonelajeEstimado': tonelajeEstimado,
      'numeroGuia': numeroGuia,
      'horaEntradaFabrica': horaEntradaFabrica?.toIso8601String(),
      'horaEntradaBascula': horaEntradaBascula?.toIso8601String(),
      'horaCarga': horaCarga?.toIso8601String(),
      'horaSalidaBascula': horaSalidaBascula?.toIso8601String(),
      'horaSalida': horaSalida?.toIso8601String(),
      'pesoEntrada': pesoEntrada,
      'pesoSalida': pesoSalida,
      'pesoNeto': pesoNeto,
      'estado': estado,
      'observaciones': observaciones,
      'syncId': syncId,
      'sincronizado': sincronizado,
    };
  }
}
