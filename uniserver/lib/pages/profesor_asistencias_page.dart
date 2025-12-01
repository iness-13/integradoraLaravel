import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../models/clase_regularizacion_model.dart';
import 'package:uniserver/config.dart';

class ProfesorAsistenciasPage extends StatefulWidget {
  final int profesorId;

  const ProfesorAsistenciasPage({
    Key? key,
    required this.profesorId,
  }) : super(key: key);

  @override
  State<ProfesorAsistenciasPage> createState() =>
      _ProfesorAsistenciasPageState();
}

class _ProfesorAsistenciasPageState extends State<ProfesorAsistenciasPage> {
  static const Color _primaryBlue = Color(0xFF007A9E);

  static final String _clasesBaseUrl =
      '${AppConfig.baseUrl}/clases_regularizacion';
  static final String _alumnosClaseBaseUrl =
      '${AppConfig.baseUrl}/clases_regularizacion';

  late Future<List<ClaseRegularizacion>> _futureClases;
  List<ClaseRegularizacion> _clases = [];

  ClaseRegularizacion? _claseSeleccionada;
  DateTime _fechaSeleccionada = DateTime.now();

  bool _cargandoAlumnos = false;
  List<AlumnoAsistencia> _alumnos = [];

  final Map<int, String> _estadoAsistencia = {};

  @override
  void initState() {
    super.initState();
    _futureClases = _fetchClasesProfesor(widget.profesorId);
  }

  // ========= Mensaje tipo snackbar =========
  void _showTopMessage(String message, {bool success = true}) {
    final bg = success ? _primaryBlue : Colors.redAccent;

    if (!mounted) return;

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.only(
          left: 16,
          right: 16,
          bottom: 16,
        ),
        backgroundColor: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        content: Row(
          children: [
            Icon(
              success ? Icons.check_circle_outline : Icons.error_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ===================== CLASES DEL PROFESOR =====================

  Future<List<ClaseRegularizacion>> _fetchClasesProfesor(
      int profesorId) async {
    final uri = Uri.parse('$_clasesBaseUrl?profesor_id=$profesorId');
    debugPrint('GET $uri');

    final resp = await http.get(uri);

    if (resp.statusCode != 200) {
      throw Exception(
          'Error al obtener clases (HTTP ${resp.statusCode}): ${resp.body}');
    }

    final body = jsonDecode(resp.body);
    final List data = body is List ? body : (body['data'] ?? body);

    final clases = data
        .map(
          (e) => ClaseRegularizacion.fromJson(
        e as Map<String, dynamic>,
      ),
    )
        .toList()
        .cast<ClaseRegularizacion>();

    _clases = clases;
    return clases;
  }

  // ===================== ALUMNOS DE LA CLASE =====================

  Future<void> _cargarAlumnosDeClase(ClaseRegularizacion clase) async {
    setState(() {
      _cargandoAlumnos = true;
      _alumnos.clear();
      _estadoAsistencia.clear();
    });

    try {
      final uri =
      Uri.parse('$_alumnosClaseBaseUrl/${clase.claseId}/alumnos');
      debugPrint('GET $uri');

      final resp = await http.get(uri);

      if (resp.statusCode != 200) {
        throw Exception(
            'Error al obtener alumnos (HTTP ${resp.statusCode}): ${resp.body}');
      }

      final body = jsonDecode(resp.body);
      final List data = body is List ? body : (body['data'] ?? body);

      final seen = <int>{};
      _alumnos = [];

      for (final item in data) {
        final alumno = AlumnoAsistencia.fromJson(
          Map<String, dynamic>.from(item as Map),
        );
        if (seen.add(alumno.id)) {
          _alumnos.add(alumno);
          _estadoAsistencia[alumno.id] = 'A';
        }
      }
    } catch (e) {
      if (!mounted) return;
      _showTopMessage('Error cargando alumnos: $e', success: false);
    } finally {
      if (mounted) {
        setState(() {
          _cargandoAlumnos = false;
        });
      }
    }
  }

  // ===================== GUARDAR ASISTENCIA =====================

  Future<void> _guardarAsistencia() async {
    if (_claseSeleccionada == null) {
      _showTopMessage('Selecciona una clase primero', success: false);
      return;
    }

    if (_alumnos.isEmpty) {
      _showTopMessage(
          'No hay alumnos para registrar asistencia', success: false);
      return;
    }

    final payload = {
      'clase_id': _claseSeleccionada!.claseId,
      'fecha': _fechaSeleccionada.toIso8601String().substring(0, 10),
      'asistencias': _alumnos
          .map(
            (a) => {
          'alumno_id': a.id,
          'estado': _estadoAsistencia[a.id] ?? 'A', // A,R,F
        },
      )
          .toList(),
    };

    try {
      final uri =
      Uri.parse('${AppConfig.baseUrl}/asistencias/registrar');
      debugPrint('POST $uri');
      debugPrint('Body: ${jsonEncode(payload)}');

      final resp = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      if (!mounted) return;

      if (resp.statusCode == 200 || resp.statusCode == 201) {
        _showTopMessage('Asistencia guardada correctamente ✅');
      } else {
        _showTopMessage(
          'Error al guardar asistencia (HTTP ${resp.statusCode})',
          success: false,
        );
      }
    } catch (e) {
      if (!mounted) return;
      _showTopMessage('Error al guardar asistencia: $e', success: false);
    }
  }

  // ===================== UI =====================

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isSmall = width < 360;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F9FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: _primaryBlue),
        centerTitle: true,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.group_rounded, color: _primaryBlue, size: 24),
            const SizedBox(width: 8),
            Text(
              'Registro de asistencias',
              style: TextStyle(
                color: _primaryBlue,
                fontWeight: FontWeight.bold,
                fontSize: isSmall ? 18 : 19,
                letterSpacing: 1.1,
              ),
            ),
          ],
        ),
      ),
      floatingActionButton:
      (_claseSeleccionada != null && _alumnos.isNotEmpty)
          ? FloatingActionButton.extended(
        onPressed: _guardarAsistencia,
        backgroundColor: _primaryBlue,
        icon: const Icon(Icons.save_rounded),
        label: const Text('Guardar'),
      )
          : null,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE8F8F5), Color(0xFFECF9FA)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: FutureBuilder<List<ClaseRegularizacion>>(
          future: _futureClases,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: _primaryBlue),
              );
            }

            if (snap.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'Error al cargar tus clases:\n${snap.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            }

            final clases = snap.data ?? [];
            if (clases.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'No tienes clases asignadas para registrar asistencia.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _primaryBlue,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              );
            }

            _clases = clases;

            return Column(
              children: [
                const SizedBox(height: 12),

                // ---------- TARJETA DE FILTROS ----------
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isSmall ? 12 : 16,
                  ),
                  child: Container(
                    padding: EdgeInsets.all(isSmall ? 10 : 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Dropdown de clase
                        Row(
                          children: [
                            const Icon(Icons.class_rounded,
                                color: _primaryBlue),
                            const SizedBox(width: 8),
                            Expanded(
                              child:
                              DropdownButtonFormField<ClaseRegularizacion>(
                                decoration: const InputDecoration(
                                  labelText: 'Selecciona la clase',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                                value: _claseSeleccionada,
                                items: _clases
                                    .map(
                                      (c) =>
                                      DropdownMenuItem<
                                          ClaseRegularizacion>(
                                        value: c,
                                        child: Text(
                                          c.nombreClase,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                )
                                    .toList(),
                                onChanged: (value) {
                                  if (value == null) return;
                                  setState(() {
                                    _claseSeleccionada = value;
                                  });
                                  _cargarAlumnosDeClase(value);
                                },
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // Selector de fecha
                        Row(
                          children: [
                            const Icon(Icons.calendar_today_rounded,
                                color: _primaryBlue),
                            const SizedBox(width: 8),
                            Expanded(
                              child: InkWell(
                                onTap: () async {
                                  final picked = await showDatePicker(
                                    context: context,
                                    firstDate: DateTime(2024, 1, 1),
                                    lastDate: DateTime(2030, 12, 31),
                                    initialDate: _fechaSeleccionada,
                                  );
                                  if (picked != null) {
                                    setState(() {
                                      _fechaSeleccionada = picked;
                                    });
                                  }
                                },
                                child: InputDecorator(
                                  decoration: const InputDecoration(
                                    labelText: 'Fecha de la sesión',
                                    border: OutlineInputBorder(),
                                    isDense: true,
                                  ),
                                  child: Text(
                                    '${_fechaSeleccionada.day.toString().padLeft(2, '0')}/'
                                        '${_fechaSeleccionada.month.toString().padLeft(2, '0')}/'
                                        '${_fechaSeleccionada.year}',
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                Expanded(
                  child: _claseSeleccionada == null
                      ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'Selecciona una clase para ver el listado de alumnos.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _primaryBlue,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  )
                      : _cargandoAlumnos
                      ? const Center(
                    child: CircularProgressIndicator(
                        color: _primaryBlue),
                  )
                      : _alumnos.isEmpty
                      ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'Esta clase aún no tiene alumnos inscritos.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _primaryBlue,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  )
                      : ListView.builder(
                    padding: EdgeInsets.symmetric(
                      horizontal: isSmall ? 12 : 16,
                      vertical: 4,
                    ),
                    itemCount: _alumnos.length,
                    itemBuilder: (_, i) =>
                        _alumnoRow(_alumnos[i], isSmall),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ---------- fila de alumno ----------
  Widget _alumnoRow(AlumnoAsistencia alumno, bool isSmall) {
    final estado = _estadoAsistencia[alumno.id] ?? 'A';

    Widget _opcion(String value, String label, Color color) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Radio<String>(
            value: value,
            groupValue: estado,
            activeColor: color,
            visualDensity: isSmall
                ? const VisualDensity(horizontal: -2, vertical: -2)
                : VisualDensity.standard,
            onChanged: (val) {
              setState(() {
                _estadoAsistencia[alumno.id] = val ?? 'A';
              });
            },
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: isSmall ? 11 : 12,
              color: color,
            ),
          ),
        ],
      );
    }

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isSmall ? 10 : 12,
          vertical: isSmall ? 6 : 8,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              alumno.nombre,
              style: TextStyle(
                fontSize: isSmall ? 14 : 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            if ((alumno.carrera ?? '').isNotEmpty)
              Text(
                alumno.carrera!,
                style: TextStyle(
                  fontSize: isSmall ? 11 : 12,
                  color: Colors.grey.shade700,
                ),
              ),
            const SizedBox(height: 4),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _opcion('A', 'Asistió', Colors.green),
                  _opcion('R', 'Retardo', Colors.orange),
                  _opcion('F', 'Faltó', Colors.redAccent),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===================== MODELO AUXILIAR =====================

class AlumnoAsistencia {
  final int id;
  final String nombre;
  final String? carrera;

  AlumnoAsistencia({
    required this.id,
    required this.nombre,
    this.carrera,
  });

  factory AlumnoAsistencia.fromJson(Map<String, dynamic> json) {
    return AlumnoAsistencia(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 0,
      nombre: (json['nombre'] ??
          json['name'] ??
          json['nombre_alumno'] ??
          'Alumno sin nombre')
          .toString(),
      carrera: json['carrera']?.toString(),
    );
  }
}
