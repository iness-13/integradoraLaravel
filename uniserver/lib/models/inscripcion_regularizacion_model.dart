class InscripcionRegularizacion {
  final int? id;
  final bool asistio;
  final String? codigoConfirmacion;
  final DateTime? fechaInscripcion;

  InscripcionRegularizacion({
    this.id,
    this.asistio = false,
    this.codigoConfirmacion,
    this.fechaInscripcion,
  });

  factory InscripcionRegularizacion.fromJson(Map<String, dynamic> json) {
    return InscripcionRegularizacion(
      id: json['id'],
      asistio: json['asistio'] == 1 || json['asistio'] == true,
      codigoConfirmacion: json['codigo_confirmacion'],
      fechaInscripcion: json['fecha_inscripcion'] != null
          ? DateTime.tryParse(json['fecha_inscripcion'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'asistio': asistio,
      'codigo_confirmacion': codigoConfirmacion,
      'fecha_inscripcion': fechaInscripcion?.toIso8601String(),
    };
  }
}
