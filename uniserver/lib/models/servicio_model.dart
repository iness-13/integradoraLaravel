// servicio_model.dart
class Servicio {
  final int? id;
  final String empresaOrganizacion;
  final String? nombreComercial;
  final String giro;
  final String? nombreContacto;
  final String? telefono;
  final String? correo;
  final String? domicilio;
  final String? estado;
  final String? municipioDelegacion;
  final String? domicilioExtra;
  final String? nivelAcademico;
  final String? perfilRequerido;
  final String? horarios;
  final String? conocimientosNecesarios;
  final String? modalidad;
  final String? descripcion;
  final String? urlUbicacion;
  final String? imagen; // ruta retornada por API, ej: "servicios/xxxxx.png"

  Servicio({
    this.id,
    required this.empresaOrganizacion,
    this.nombreComercial,
    required this.giro,
    this.nombreContacto,
    this.telefono,
    this.correo,
    this.domicilio,
    this.estado,
    this.municipioDelegacion,
    this.domicilioExtra,
    this.nivelAcademico,
    this.perfilRequerido,
    this.horarios,
    this.conocimientosNecesarios,
    this.modalidad,
    this.descripcion,
    this.urlUbicacion,
    this.imagen,
  });

  factory Servicio.fromJson(Map<String, dynamic> json) => Servicio(
    id: json['id'],
    empresaOrganizacion: json['empresa_organizacion'] ?? '',
    nombreComercial: json['nombre_comercial'],
    giro: json['giro'] ?? '',
    nombreContacto: json['nombre_contacto'],
    telefono: json['telefono'],
    correo: json['correo'],
    domicilio: json['domicilio'],
    estado: json['estado'],
    municipioDelegacion: json['municipio_delegacion'],
    domicilioExtra: json['domicilio_extra'],
    nivelAcademico: json['nivel_academico'],
    perfilRequerido: json['perfil_requerido'],
    horarios: json['horarios'],
    conocimientosNecesarios: json['conocimientos_necesarios'],
    modalidad: json['modalidad'],
    descripcion: json['descripcion'],
    urlUbicacion: json['url_ubicacion'],
    imagen: json['imagen'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'empresa_organizacion': empresaOrganizacion,
    'nombre_comercial': nombreComercial,
    'giro': giro,
    'nombre_contacto': nombreContacto,
    'telefono': telefono,
    'correo': correo,
    'domicilio': domicilio,
    'estado': estado,
    'municipio_delegacion': municipioDelegacion,
    'domicilio_extra': domicilioExtra,
    'nivel_academico': nivelAcademico,
    'perfil_requerido': perfilRequerido,
    'horarios': horarios,
    'conocimientos_necesarios': conocimientosNecesarios,
    'modalidad': modalidad,
    'descripcion': descripcion,
    'url_ubicacion': urlUbicacion,
    'imagen': imagen,
  };

  // Construye la URL pública completa para la imagen (ajusta base si corresponde)
  String? imagenUrl(String baseStorageUrl) {
    if (imagen == null) return null;
    return '$baseStorageUrl/$imagen';
  }
}
