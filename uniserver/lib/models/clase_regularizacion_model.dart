// lib/models/clase_regularizacion_model.dart

class ClaseRegularizacion {
  int? claseId;
  String nombreClase;
  String? descripcionC;
  int cupo;
  String horario;
  String? lugar;
  bool activo;
  int? profesorId;        // 👈 PROFESOR ASIGNADO
  DateTime? createdAt;
  DateTime? updatedAt;

  // 👉 Getter universal para usar clase.id
  int get id => claseId ?? 0;

  ClaseRegularizacion({
    this.claseId,
    required this.nombreClase,
    this.descripcionC,
    required this.cupo,
    required this.horario,
    this.lugar,
    required this.activo,
    this.profesorId,
    this.createdAt,
    this.updatedAt,
  });

  // ============================
  //      JSON → MODELO
  // ============================
  factory ClaseRegularizacion.fromJson(Map<String, dynamic> json) {
    return ClaseRegularizacion(
      claseId: json['clase_id'] ?? json['id'],        // 👈 fallback robusto
      nombreClase: json['nombre_clase'] ?? '',
      descripcionC: json['descripcion_c'],
      cupo: json['cupo'] ?? 0,
      horario: json['horario'] ?? '',
      lugar: json['lugar'],
      activo: json['activo'] == true || json['activo'] == 1,
      profesorId: json['profesor_id'],
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'])
          : null,
    );
  }

  // ============================
  //        MODELO → JSON
  // ============================
  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'clase_id': claseId,
      'nombre_clase': nombreClase,
      'descripcion_c': descripcionC,
      'cupo': cupo,
      'horario': horario,
      'lugar': lugar,
      'activo': activo,
      'profesor_id': profesorId,
    };

    // Elimina valores nulos antes de enviar a Laravel
    data.removeWhere((key, value) => value == null);

    return data;
  }
}
