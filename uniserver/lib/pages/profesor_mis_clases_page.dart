// lib/pages/profesor_mis_clases_page.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../models/clase_regularizacion_model.dart';
import 'package:uniserver/config.dart';

// 👇 importa la nueva página de detalle
import 'profesor_clase_detalle_page.dart';

class ProfesorMisClasesPage extends StatefulWidget {
  final int profesorId;

  const ProfesorMisClasesPage({Key? key, required this.profesorId})
      : super(key: key);

  @override
  State<ProfesorMisClasesPage> createState() => _ProfesorMisClasesPageState();
}

class _ProfesorMisClasesPageState extends State<ProfesorMisClasesPage> {
  late Future<List<ClaseRegularizacion>> _future;

  static const Color _primaryBlue = Color(0xFF007A9E);

  static const String _baseUrl = '${AppConfig.baseUrl}/clases_regularizacion';

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = _fetchClasesProfesor(widget.profesorId);
  }

  Future<void> _refresh() async {
    setState(_load);
  }

  Future<List<ClaseRegularizacion>> _fetchClasesProfesor(int profesorId) async {
    final uri = Uri.parse('$_baseUrl?profesor_id=$profesorId');
    debugPrint('GET $uri');

    final resp = await http.get(uri);
    debugPrint('Status: ${resp.statusCode}');
    debugPrint('Body: ${resp.body}');

    if (resp.statusCode == 200) {
      final body = jsonDecode(resp.body);
      final List<dynamic> data =
      body is List ? body : (body['data'] ?? body);

      return data
          .map(
            (e) => ClaseRegularizacion.fromJson(
          e as Map<String, dynamic>,
        ),
      )
          .toList();
    } else {
      throw Exception(
        'HTTP ${resp.statusCode} - Error al obtener clases del profesor ($profesorId): ${resp.body}',
      );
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

  Widget _tile(ClaseRegularizacion c) {
    final activa = c.activo;
    final width = MediaQuery.of(context).size.width;
    final isSmall = width < 360;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        // 👇 Navegamos al detalle de la clase
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProfesorClaseDetallePage(clase: c),
          ),
        );
      },
      child: Container(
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
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: activa
                      ? _primaryBlue.withOpacity(0.12)
                      : Colors.grey.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.class_outlined,
                  color: activa ? _primaryBlue : Colors.grey,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.nombreClase,
                      style: TextStyle(
                        fontSize: isSmall ? 15 : 16,
                        fontWeight: FontWeight.bold,
                        color: _primaryBlue,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if ((c.descripcionC ?? '').isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(
                          c.descripcionC!,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        _infoChip(
                          icon: Icons.access_time_rounded,
                          label: c.horario,
                        ),
                        _infoChip(
                          icon: Icons.location_on_outlined,
                          label: c.lugar ?? '-',
                        ),
                        _infoChip(
                          icon: Icons.people_outline,
                          label: 'Cupo: ${c.cupo}',
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: activa
                              ? Colors.green.withOpacity(0.12)
                              : Colors.grey.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              activa
                                  ? Icons.check_circle_outline
                                  : Icons.pause_circle_outline,
                              size: 16,
                              color: activa ? Colors.green : Colors.grey,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              activa ? 'Activa' : 'Inactiva',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: activa ? Colors.green : Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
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
            const Icon(Icons.class_outlined, color: _primaryBlue, size: 24),
            const SizedBox(width: 8),
            Text(
              'Mis clases asignadas',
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
          child: FutureBuilder<List<ClaseRegularizacion>>(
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
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Error al cargar tus clases',
                            style: TextStyle(
                              color: Colors.redAccent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0),
                            child: Text(
                              '${snap.error}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ],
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
                        'No tienes clases asignadas aún',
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
                itemBuilder: (_, i) => _tile(list[i]),
              );
            },
          ),
        ),
      ),
    );
  }
}
