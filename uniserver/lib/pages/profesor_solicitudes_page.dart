// lib/pages/profesor_solicitudes_page.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:uniserver/config.dart';

class SolicitudRegularizacion {
  final int inscripcionId;
  final int? alumnoId;
  final int? claseId;
  final String estado;
  final String alumnoNombre;
  final String? alumnoEmail;
  final String claseNombre;
  final String? horario;
  final String? lugar;
  final DateTime? fechaInscripcion;

  SolicitudRegularizacion({
    required this.inscripcionId,
    required this.estado,
    required this.alumnoNombre,
    required this.claseNombre,
    this.alumnoId,
    this.alumnoEmail,
    this.claseId,
    this.horario,
    this.lugar,
    this.fechaInscripcion,
  });

  factory SolicitudRegularizacion.fromJson(Map<String, dynamic> json) {
    final alumno = json['alumno'];
    final clase = json['clase'];

    int? _toInt(dynamic v) =>
        v == null ? null : (v is int ? v : int.tryParse(v.toString()));

    return SolicitudRegularizacion(
      inscripcionId: _toInt(json['inscripcion_id']) ?? 0,
      alumnoId: _toInt(json['alumno_id']),
      claseId: _toInt(json['clase_id']),
      estado: (json['estado'] ?? 'pendiente').toString(),
      alumnoNombre: alumno != null
          ? (alumno['name']?.toString() ?? 'Alumno sin nombre')
          : 'Alumno #${json['alumno_id'] ?? '-'}',
      alumnoEmail: alumno != null ? alumno['email']?.toString() : null,
      claseNombre: clase != null
          ? (clase['nombre_clase']?.toString() ?? 'Clase sin nombre')
          : 'Clase #${json['clase_id'] ?? '-'}',
      horario: clase != null ? clase['horario']?.toString() : null,
      lugar: clase != null ? clase['lugar']?.toString() : null,
      fechaInscripcion: json['fecha_inscripcion'] != null
          ? DateTime.tryParse(json['fecha_inscripcion'].toString())
          : null,
    );
  }
}

class ProfesorSolicitudesPage extends StatefulWidget {
  final int profesorId;

  const ProfesorSolicitudesPage({Key? key, required this.profesorId})
      : super(key: key);

  @override
  State<ProfesorSolicitudesPage> createState() =>
      _ProfesorSolicitudesPageState();
}

class _ProfesorSolicitudesPageState extends State<ProfesorSolicitudesPage> {
  static const Color _primaryBlue = Color(0xFF007A9E);

  static const String _baseUrl =
      '${AppConfig.baseUrl}/inscripciones_regularizacion';

  late Future<List<SolicitudRegularizacion>> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  // ===== Banner superior reutilizable =====
  void _showTopMessage(String message, {bool success = true}) {
    final overlay = Overlay.of(context);
    if (overlay == null) return;

    final bg = success ? _primaryBlue : Colors.redAccent;

    final entry = OverlayEntry(
      builder: (ctx) => SafeArea(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.18),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(
                    success
                        ? Icons.check_circle_outline
                        : Icons.error_outline,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      message,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    overlay.insert(entry);
    Future.delayed(const Duration(seconds: 2), () {
      entry.remove();
    });
  }

  void _load() {
    _future = _fetchSolicitudesPendientes();
  }

  Future<void> _refresh() async {
    setState(_load);
  }

  Future<List<SolicitudRegularizacion>> _fetchSolicitudesPendientes() async {
    final uri = Uri.parse(
      '$_baseUrl?profesor_id=${widget.profesorId}&estado=pendiente',
    );

    final resp = await http.get(uri);

    if (resp.statusCode == 200) {
      final body = jsonDecode(resp.body);
      final List<dynamic> data = body is List ? body : (body['data'] ?? body);

      return data
          .map(
            (e) => SolicitudRegularizacion.fromJson(
          Map<String, dynamic>.from(e as Map),
        ),
      )
          .toList();
    } else {
      throw Exception(
        'Error al obtener solicitudes de inscripciones: ${resp.body}',
      );
    }
  }

  Future<void> _cambiarEstado(
      SolicitudRegularizacion s, String nuevoEstado) async {
    final uri = Uri.parse('$_baseUrl/${s.inscripcionId}');

    try {
      final resp = await http.put(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'estado': nuevoEstado}),
      );

      if (!mounted) return;

      if (resp.statusCode == 200) {
        _showTopMessage(
          nuevoEstado == 'aceptada'
              ? 'Solicitud aceptada ✅'
              : 'Solicitud rechazada',
          success: nuevoEstado == 'aceptada',
        );
        _refresh();
      } else {
        _showTopMessage(
          'Error al actualizar solicitud: ${resp.body}',
          success: false,
        );
      }
    } catch (e) {
      if (!mounted) return;
      _showTopMessage('Error al actualizar solicitud: $e', success: false);
    }
  }

  Widget _infoChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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

  Color _estadoColor(String estado) {
    switch (estado) {
      case 'aceptada':
        return Colors.green;
      case 'rechazada':
        return Colors.redAccent;
      default:
        return Colors.orange;
    }
  }

  String _estadoLabel(String estado) {
    switch (estado) {
      case 'aceptada':
        return 'Aceptada';
      case 'rechazada':
        return 'Rechazada';
      default:
        return 'Pendiente';
    }
  }

  Widget _solicitudTile(SolicitudRegularizacion s) {
    final esPendiente = s.estado == 'pendiente';
    final width = MediaQuery.of(context).size.width;
    final isSmall = width < 360;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: _primaryBlue.withOpacity(0.25),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isSmall ? 12 : 16,
          vertical: isSmall ? 10 : 14,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cabecera
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: _primaryBlue.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person_outline,
                    color: _primaryBlue,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.alumnoNombre,
                        style: TextStyle(
                          fontSize: isSmall ? 15 : 16,
                          fontWeight: FontWeight.bold,
                          color: _primaryBlue,
                        ),
                      ),
                      if (s.alumnoEmail != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          s.alumnoEmail!,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _estadoColor(s.estado).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        s.estado == 'pendiente'
                            ? Icons.mark_email_unread_outlined
                            : (s.estado == 'aceptada'
                            ? Icons.check_circle_outline
                            : Icons.cancel_outlined),
                        size: 16,
                        color: _estadoColor(s.estado),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _estadoLabel(s.estado),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _estadoColor(s.estado),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Info clase
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.class_outlined,
                    size: 20, color: _primaryBlue),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    s.claseNombre,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _primaryBlue,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 6),

            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                if (s.horario != null && s.horario!.isNotEmpty)
                  _infoChip(
                    icon: Icons.access_time_rounded,
                    label: s.horario!,
                  ),
                if (s.lugar != null && s.lugar!.isNotEmpty)
                  _infoChip(
                    icon: Icons.location_on_outlined,
                    label: s.lugar!,
                  ),
                if (s.fechaInscripcion != null)
                  _infoChip(
                    icon: Icons.calendar_today_outlined,
                    label:
                    'Solicitado: ${s.fechaInscripcion!.day.toString().padLeft(2, '0')}/${s.fechaInscripcion!.month.toString().padLeft(2, '0')}',
                  ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed:
                  esPendiente ? () => _cambiarEstado(s, 'rechazada') : null,
                  icon: const Icon(Icons.close_rounded, size: 18),
                  label: const Text('Rechazar'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.redAccent,
                    side: const BorderSide(color: Colors.redAccent),
                    padding: EdgeInsets.symmetric(
                      horizontal: isSmall ? 8 : 10,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed:
                  esPendiente ? () => _cambiarEstado(s, 'aceptada') : null,
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: const Text('Aceptar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryBlue,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(
                      horizontal: isSmall ? 10 : 12,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isSmall = width < 360;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F9FB),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: true,
        iconTheme: const IconThemeData(color: _primaryBlue),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.group_add_rounded, color: _primaryBlue, size: 24),
            const SizedBox(width: 8),
            Text(
              'Solicitudes de alumnos',
              style: TextStyle(
                color: _primaryBlue,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.1,
                fontSize: isSmall ? 18 : 19,
              ),
            ),
          ],
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE8F8F5), Color(0xFFECF9FA)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: FutureBuilder<List<SolicitudRegularizacion>>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return ListView(
                  children: const [
                    SizedBox(height: 200),
                    Center(child: CircularProgressIndicator()),
                  ],
                );
              }

              if (snap.hasError) {
                return ListView(
                  children: [
                    const SizedBox(height: 80),
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Error al cargar solicitudes',
                              style: TextStyle(
                                color: Colors.redAccent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${snap.error}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              }

              final list = snap.data ?? [];

              if (list.isEmpty) {
                return ListView(
                  children: const [
                    SizedBox(height: 80),
                    Center(
                      child: Text(
                        'No tienes solicitudes pendientes',
                        style: TextStyle(
                          color: _primaryBlue,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                itemCount: list.length,
                itemBuilder: (_, i) => _solicitudTile(list[i]),
              );
            },
          ),
        ),
      ),
    );
  }
}
