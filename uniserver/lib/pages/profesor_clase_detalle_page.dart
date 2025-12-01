import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../models/clase_regularizacion_model.dart';
import 'package:uniserver/config.dart';

class AlumnoInscrito {
  final int alumnoId;
  final int inscripcionId;
  final String nombre;
  final String? email;
  final String? carrera;

  AlumnoInscrito({
    required this.alumnoId,
    required this.inscripcionId,
    required this.nombre,
    this.email,
    this.carrera,
  });

  factory AlumnoInscrito.fromJson(Map<String, dynamic> json) {
    int _toInt(dynamic v) =>
        v is int ? v : int.tryParse(v.toString()) ?? 0;

    return AlumnoInscrito(
      alumnoId: _toInt(json['id'] ?? json['alumno_id']),
      inscripcionId: _toInt(json['inscripcion_id']),
      nombre: (json['nombre'] ??
          json['name'] ??
          json['nombre_alumno'] ??
          'Alumno sin nombre')
          .toString(),
      email: json['email']?.toString(),
      carrera: json['carrera']?.toString(),
    );
  }
}

class ProfesorClaseDetallePage extends StatefulWidget {
  final ClaseRegularizacion clase;

  const ProfesorClaseDetallePage({
    Key? key,
    required this.clase,
  }) : super(key: key);

  @override
  State<ProfesorClaseDetallePage> createState() =>
      _ProfesorClaseDetallePageState();
}

class _ProfesorClaseDetallePageState
    extends State<ProfesorClaseDetallePage> {
  static const Color _primaryBlue = Color(0xFF007A9E);

  late Future<List<AlumnoInscrito>> _futureAlumnos;
  List<AlumnoInscrito> _alumnos = [];

  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _futureAlumnos = _fetchAlumnos();
  }

  Future<List<AlumnoInscrito>> _fetchAlumnos() async {
    final clase = widget.clase;
    final uri = Uri.parse(
      '${AppConfig.baseUrl}/clases_regularizacion/${clase.claseId}/alumnos',
    );

    final resp = await http.get(uri);

    if (resp.statusCode != 200) {
      throw Exception(
        'HTTP ${resp.statusCode}: ${resp.body}',
      );
    }

    final body = jsonDecode(resp.body);
    final List data = body is List ? body : (body['data'] ?? body);

    final alumnos = data
        .map((e) => AlumnoInscrito.fromJson(
      Map<String, dynamic>.from(e as Map),
    ))
        .toList()
        .cast<AlumnoInscrito>();

    _alumnos = alumnos;
    _cargando = false;

    return alumnos;
  }

  Future<void> _refresh() async {
    setState(() {
      _cargando = true;
      _futureAlumnos = _fetchAlumnos();
    });
  }

  void _showSnack(String msg,
      {bool error = false}) {
    if (!mounted) return;
    final width = MediaQuery.of(context).size.width;
    final isSmall = width < 360;

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(12),
        backgroundColor: error ? Colors.redAccent : _primaryBlue,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        content: Row(
          children: [
            Icon(
              error ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
              size: isSmall ? 18 : 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                msg,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isSmall ? 12 : 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _expulsarAlumno(AlumnoInscrito a) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Expulsar alumno',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: _primaryBlue,
            ),
          ),
          content: Text(
            '¿Seguro que deseas expulsar a "${a.nombre}" de esta clase?\n\n'
                'La inscripción quedará marcada como rechazada.',
            style: const TextStyle(fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text(
                'Cancelar',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Expulsar'),
            ),
          ],
        );
      },
    );

    if (ok != true) return;

    try {
      final uri = Uri.parse(
        '${AppConfig.baseUrl}/inscripciones_regularizacion/${a.inscripcionId}',
      );

      final resp = await http.put(
        uri,
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'estado': 'rechazada', // 👈 valor válido en tu backend
        }),
      );

      if (!mounted) return;

      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        setState(() {
          _alumnos.removeWhere(
                  (x) => x.inscripcionId == a.inscripcionId);
        });
        _showSnack(
          'Alumno "${a.nombre}" expulsado de la clase.',
          error: false,
        );
      } else {
        _showSnack(
          'Error al expulsar alumno [${resp.statusCode}].',
          error: true,
        );
      }
    } catch (e) {
      if (!mounted) return;
      _showSnack(
        'Error inesperado al expulsar alumno.',
        error: true,
      );
    }
  }

  Widget _infoChip(IconData icon, String label) {
    return Container(
      padding:
      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFE0F7FA),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: _primaryBlue),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: _primaryBlue,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _alumnoTile(AlumnoInscrito a) {
    final width = MediaQuery.of(context).size.width;
    final isSmall = width < 360;

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isSmall ? 10 : 14,
          vertical: isSmall ? 8 : 10,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: isSmall ? 20 : 22,
              backgroundColor:
              _primaryBlue.withOpacity(0.12),
              child: Text(
                a.nombre.isNotEmpty
                    ? a.nombre[0].toUpperCase()
                    : '?',
                style: TextStyle(
                  color: _primaryBlue,
                  fontWeight: FontWeight.bold,
                  fontSize: isSmall ? 16 : 18,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    a.nombre,
                    style: TextStyle(
                      fontSize: isSmall ? 14 : 15,
                      fontWeight: FontWeight.w600,
                      color: _primaryBlue,
                    ),
                  ),
                  if (a.carrera != null &&
                      a.carrera!.isNotEmpty)
                    Text(
                      a.carrera!,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  if (a.email != null &&
                      a.email!.isNotEmpty)
                    Text(
                      a.email!,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: () => _expulsarAlumno(a),
              icon: const Icon(
                Icons.person_remove_alt_1_rounded,
                size: 18,
                color: Colors.redAccent,
              ),
              label: Text(
                'Expulsar',
                style: TextStyle(
                  color: Colors.redAccent,
                  fontSize: isSmall ? 11 : 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.redAccent),
                padding: EdgeInsets.symmetric(
                  horizontal: isSmall ? 8 : 10,
                  vertical: 6,
                ),
                minimumSize:
                Size(0, isSmall ? 34 : 36),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final clase = widget.clase;
    final width = MediaQuery.of(context).size.width;
    final isSmall = width < 360;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F9FB),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        iconTheme:
        const IconThemeData(color: _primaryBlue),
        centerTitle: true,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.class_rounded,
                color: _primaryBlue,
                size: isSmall ? 22 : 24),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                clase.nombreClase,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _primaryBlue,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1,
                  fontSize: isSmall ? 17 : 19,
                ),
              ),
            ),
          ],
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFE8F8F5),
              Color(0xFFECF9FA)
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: FutureBuilder<List<AlumnoInscrito>>(
            future: _futureAlumnos,
            builder: (context, snap) {
              if (snap.connectionState ==
                  ConnectionState.waiting &&
                  _cargando) {
                return ListView(
                  children: const [
                    SizedBox(height: 200),
                    Center(
                      child: CircularProgressIndicator(
                        color: _primaryBlue,
                      ),
                    ),
                  ],
                );
              }

              if (snap.hasError) {
                return ListView(
                  children: const [
                    SizedBox(height: 80),
                    Center(
                      child: Text(
                        'Error al cargar alumnos de la clase',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                );
              }

              final alumnos =
              _alumnos.isNotEmpty ? _alumnos : (snap.data ?? []);

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // ====== Tarjeta de detalles de la clase ======
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(18),
                    ),
                    child: Padding(
                      padding:
                      const EdgeInsets.all(14.0),
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Detalles de la clase',
                            style: TextStyle(
                              fontSize:
                              isSmall ? 15 : 16,
                              fontWeight: FontWeight.bold,
                              color: _primaryBlue,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              _infoChip(
                                Icons.access_time_rounded,
                                clase.horario,
                              ),
                              _infoChip(
                                Icons.location_on_outlined,
                                clase.lugar ?? '-',
                              ),
                              _infoChip(
                                Icons.people_outline,
                                'Cupo: ${clase.cupo}',
                              ),
                            ],
                          ),
                          if ((clase.descripcionC ?? '')
                              .isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(
                              clase.descripcionC!,
                              style: TextStyle(
                                fontSize: 13,
                                color:
                                Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    'Alumnos inscritos',
                    style: TextStyle(
                      fontSize: isSmall ? 15 : 16,
                      fontWeight: FontWeight.bold,
                      color: _primaryBlue,
                    ),
                  ),
                  const SizedBox(height: 8),

                  if (alumnos.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 20),
                      child: Center(
                        child: Text(
                          'Aún no hay alumnos inscritos en esta clase.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _primaryBlue,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    )
                  else
                    ...alumnos
                        .map(_alumnoTile)
                        .toList(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
