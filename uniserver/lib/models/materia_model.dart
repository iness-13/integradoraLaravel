class Materia {
  final int? materiaId;
  final String nombreM;
  final String? descripcionM;

  Materia({
    this.materiaId,
    required this.nombreM,
    this.descripcionM,
  });

  factory Materia.fromJson(Map<String, dynamic> json) {
    return Materia(
      materiaId: json['materia_id'],
      nombreM: json['nombre_m'],
      descripcionM: json['descripcion_m'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nombre_m': nombreM,
      'descripcion_m': descripcionM,
    };
  }
}
