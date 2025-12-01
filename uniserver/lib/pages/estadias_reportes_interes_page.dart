import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
// 👇 tu config global
import 'package:uniserver/config.dart';

class EstadiasReportesInteresPage extends StatefulWidget {
  const EstadiasReportesInteresPage({Key? key}) : super(key: key);

  @override
  State<EstadiasReportesInteresPage> createState() =>
      _EstadiasReportesInteresPageState();
}

class _EstadiasReportesInteresPageState
    extends State<EstadiasReportesInteresPage> {
  static const Color _primaryBlue = Color(0xFF007A9E);

  late Future<List<EmpresaInteres>> _future;

  @override
  void initState() {
    super.initState();
    _future = _fetchReporteInteres();
  }

  Future<List<EmpresaInteres>> _fetchReporteInteres() async {
    final uri = Uri.parse(
      '${AppConfig.baseUrl}/servicios-interes/resumen',
    );

    final resp = await http.get(uri);

    if (resp.statusCode != 200) {
      throw Exception('Error HTTP ${resp.statusCode}: ${resp.body}');
    }

    final body = jsonDecode(resp.body);
    final List data =
    body is List ? body : (body['data'] as List? ?? <dynamic>[]);

    return data.map((item) {
      final json = Map<String, dynamic>.from(item as Map);
      return EmpresaInteres.fromJson(json);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isSmall = width < 360;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F9FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: _primaryBlue),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.bar_chart_rounded, color: _primaryBlue, size: 24),
            const SizedBox(width: 8),
            Text(
              'Interés en Empresas',
              style: TextStyle(
                color: _primaryBlue,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.1,
                fontSize: isSmall ? 17 : 19,
              ),
            ),
          ],
        ),
      ),
      body: FutureBuilder<List<EmpresaInteres>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(
              child: CircularProgressIndicator(color: _primaryBlue),
            );
          }

          if (snap.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Error al cargar el reporte:\n${snap.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            );
          }

          final list = snap.data ?? [];
          if (list.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Aún no hay alumnos interesados en las empresas.',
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

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (context, i) {
              final e = list[i];
              return _empresaCard(context, e);
            },
          );
        },
      ),
    );
  }

  Widget _empresaCard(BuildContext context, EmpresaInteres e) {
    final width = MediaQuery.of(context).size.width;
    final isSmall = width < 360;

    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: _primaryBlue.withOpacity(0.18),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(isSmall ? 12 : 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Título + total interesados
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: isSmall ? 36 : 40,
                  height: isSmall ? 36 : 40,
                  decoration: BoxDecoration(
                    color: _primaryBlue.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.business_rounded,
                    color: _primaryBlue,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    e.empresa,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _primaryBlue,
                      fontSize: isSmall ? 15 : 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isSmall ? 8 : 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.teal.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.people_outline,
                        size: 16,
                        color: Colors.teal,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${e.totalInteresados} interesados',
                        style: const TextStyle(
                          color: Colors.teal,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),

            if (e.giro != null && e.giro!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    Icons.work_outline_rounded,
                    size: 16,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      e.giro!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: isSmall ? 11 : 12,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 10),

            Text(
              'Alumnos interesados:',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: isSmall ? 12 : 13,
              ),
            ),
            const SizedBox(height: 4),

            if (e.alumnos.isEmpty)
              Text(
                '— Sin alumnos registrados',
                style: TextStyle(
                  fontSize: isSmall ? 12 : 13,
                  color: Colors.black54,
                ),
              )
            else
              Column(
                children: e.alumnos.map((a) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.circle,
                          size: 6,
                          color: _primaryBlue,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            a.carrera != null && a.carrera!.isNotEmpty
                                ? '${a.nombre} — ${a.carrera}'
                                : a.nombre,
                            style: TextStyle(
                              fontSize: isSmall ? 12 : 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}

// ===================== MODELOS DE APOYO =====================

class EmpresaInteres {
  final int servicioId;
  final String empresa;
  final String? giro;
  final int totalInteresados;
  final List<AlumnoInteresado> alumnos;

  EmpresaInteres({
    required this.servicioId,
    required this.empresa,
    this.giro,
    required this.totalInteresados,
    required this.alumnos,
  });

  factory EmpresaInteres.fromJson(Map<String, dynamic> json) {
    final alumnosJson = json['alumnos'] as List? ?? [];
    return EmpresaInteres(
      servicioId: json['servicio_id'] is int
          ? json['servicio_id']
          : int.tryParse(json['servicio_id'].toString()) ?? 0,
      empresa: (json['empresa'] ??
          json['empresa_organizacion'] ??
          'Empresa sin nombre')
          .toString(),
      giro: json['giro']?.toString(),
      totalInteresados: json['total_interesados'] is int
          ? json['total_interesados']
          : int.tryParse(json['total_interesados'].toString()) ?? 0,
      alumnos: alumnosJson
          .map((e) =>
          AlumnoInteresado.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }
}

class AlumnoInteresado {
  final int id;
  final String nombre;
  final String? carrera;

  AlumnoInteresado({
    required this.id,
    required this.nombre,
    this.carrera,
  });

  factory AlumnoInteresado.fromJson(Map<String, dynamic> json) {
    return AlumnoInteresado(
      id: json['alumno_id'] is int
          ? json['alumno_id']
          : int.tryParse(json['alumno_id'].toString()) ?? 0,
      nombre: (json['nombre'] ??
          json['nombre_alumno'] ??
          json['name'] ??
          'Alumno sin nombre')
          .toString(),
      carrera: json['carrera']?.toString(),
    );
  }
}
