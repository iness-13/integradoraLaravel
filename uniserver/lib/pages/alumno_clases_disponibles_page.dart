// lib/pages/alumno_clases_disponibles_page.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
// 👇 URL global
import 'package:uniserver/config.dart';

/// 🔔 Notificación superior bonita (banner azul)
void showTopNotification(
    BuildContext context, {
      required String message,
      required IconData icon,
      Color color = const Color(0xFF007A9E),
    }) {
  final overlay = Overlay.of(context);
  if (overlay == null) return;

  late OverlayEntry entry;

  entry = OverlayEntry(
    builder: (context) => Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Material(
          color: Colors.transparent,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: -80, end: 0),
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) => Transform.translate(
              offset: Offset(0, value),
              child: child,
            ),
            child: Container(
              margin: const EdgeInsets.all(10),
              padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    color.withOpacity(0.95),
                    color.withOpacity(0.80),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: Row(
                children: [
                  Icon(icon, color: Colors.white, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      message,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  overlay.insert(entry);

  Future.delayed(const Duration(seconds: 3)).then((_) {
    if (entry.mounted) {
      entry.remove();
    }
  });
}

class ClaseRegularizacionLite {
  final int id;
  final String nombre;
  final String horario;
  final String? descripcion;
  final String? lugar;
  final int cupo; // cupo máximo
  final int ocupados; // cuántos ya aceptados
  final bool activo;

  bool get tieneCupo => cupo == 0 ? true : ocupados < cupo;

  ClaseRegularizacionLite({
    required this.id,
    required this.nombre,
    required this.horario,
    this.descripcion,
    this.lugar,
    required this.cupo,
    required this.ocupados,
    required this.activo,
  });

  factory ClaseRegularizacionLite.fromJson(Map<String, dynamic> json) {
    final rawId = json['clase_id'] ?? json['id'];
    final rawNombre = json['nombre_clase'] ?? json['nombre'];
    final rawHorario = json['horario'];

    // activo
    final rawActivo = json['activo'];
    bool activo;
    if (rawActivo is bool) {
      activo = rawActivo;
    } else if (rawActivo is int) {
      activo = rawActivo == 1;
    } else if (rawActivo is String) {
      activo = rawActivo == '1' || rawActivo.toLowerCase() == 'true';
    } else {
      activo = false;
    }

    // cupo máximo
    final rawCupo = json['cupo'];

    // ocupados / aceptados actuales
    final rawOcupados = json['aceptados_count'] ?? 0;

    int _toInt(dynamic v) =>
        v is int ? v : (int.tryParse(v.toString()) ?? 0);

    return ClaseRegularizacionLite(
      id: rawId is int ? rawId : int.tryParse(rawId.toString()) ?? 0,
      nombre: rawNombre?.toString() ?? '',
      horario: rawHorario?.toString() ?? '',
      descripcion: json['descripcion_c']?.toString(),
      lugar: json['lugar']?.toString(),
      cupo: _toInt(rawCupo),
      ocupados: _toInt(rawOcupados),
      activo: activo,
    );
  }
}

class AlumnoClasesDisponiblesPage extends StatefulWidget {
  final int alumnoId;

  const AlumnoClasesDisponiblesPage({
    Key? key,
    required this.alumnoId,
  }) : super(key: key);

  @override
  State<AlumnoClasesDisponiblesPage> createState() =>
      _AlumnoClasesDisponiblesPageState();
}

class _AlumnoClasesDisponiblesPageState
    extends State<AlumnoClasesDisponiblesPage> {
  late Future<List<ClaseRegularizacionLite>> _future;

  static const Color _primaryBlue = Color(0xFF007A9E);

  // 👇 ahora usan tu AppConfig.baseUrl
  static final String _clasesUrl = '${AppConfig.baseUrl}/clases_regularizacion';
  static final String _inscripcionesUrl =
      '${AppConfig.baseUrl}/inscripciones_regularizacion';

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = _fetchClases();
  }

  Future<void> _refresh() async {
    setState(_load);
  }

  // ==================
  //   HTTP GET clases
  // ==================
  Future<List<ClaseRegularizacionLite>> _fetchClases() async {
    try {
      final uri = Uri.parse(_clasesUrl);
      final resp = await http.get(uri);

      if (resp.statusCode != 200) {
        throw Exception('HTTP ${resp.statusCode}: ${resp.body}');
      }

      final body = jsonDecode(resp.body);
      final List<dynamic> data = body is List ? body : (body['data'] ?? body);

      return data
          .map(
            (e) => ClaseRegularizacionLite.fromJson(
          Map<String, dynamic>.from(e as Map),
        ),
      )
          .toList();
    } catch (e) {
      throw Exception('Error al procesar clases: $e');
    }
  }

  // ==================
  //   ENVIAR SOLICITUD
  // ==================
  Future<void> _solicitarClase(ClaseRegularizacionLite c) async {
    try {
      final alumnoId = widget.alumnoId;
      final claseId = c.id;

      final uri = Uri.parse(_inscripcionesUrl);
      final resp = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'alumno_id': alumnoId,
          'clase_id': claseId,
        }),
      );

      if (resp.statusCode == 201 || resp.statusCode == 200) {
        showTopNotification(
          context,
          message: 'Solicitud enviada para ${c.nombre}',
          icon: Icons.check_circle_outline,
          color: Colors.teal,
        );
      } else if (resp.statusCode == 409) {
        showTopNotification(
          context,
          message: 'Ya habías solicitado lugar en la clase "${c.nombre}".',
          icon: Icons.info_outline,
          color: Color(0xFF007A9E),
        );
      } else {
        showTopNotification(
          context,
          message:
          'Error al enviar solicitud [${resp.statusCode}]. Intenta más tarde.',
          icon: Icons.error_outline,
          color: Colors.redAccent,
        );
      }
    } catch (e) {
      showTopNotification(
        context,
        message: 'Error inesperado al solicitar clase.',
        icon: Icons.error_outline,
        color: Colors.redAccent,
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
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                color: _primaryBlue,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, ClaseRegularizacionLite c) {
    final activa = c.activo;
    final sinCupo = c.cupo > 0 && c.ocupados >= c.cupo;
    final puedeSolicitar = activa && !sinCupo;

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
            // header
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: isSmall ? 36 : 42,
                  height: isSmall ? 36 : 42,
                  decoration: BoxDecoration(
                    color: activa
                        ? _primaryBlue.withOpacity(0.12)
                        : Colors.grey.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.class_outlined,
                    color: activa ? _primaryBlue : Colors.grey,
                    size: isSmall ? 20 : 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    c.nombre,
                    style: TextStyle(
                      fontSize: isSmall ? 15 : 16,
                      fontWeight: FontWeight.bold,
                      color: _primaryBlue,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 6),

            if ((c.descripcion ?? '').isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  c.descripcion!,
                  style: TextStyle(
                    fontSize: isSmall ? 12 : 13,
                    color: Colors.grey.shade700,
                  ),
                ),
              ),

            // chips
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
                  label: c.cupo > 0
                      ? 'Cupo: ${c.ocupados}/${c.cupo}'
                      : 'Cupo: sin límite',
                ),
              ],
            ),

            const SizedBox(height: 10),

            // 👉 Responsive: en pantallas chicas usamos Column en lugar de Row
            LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 340;

                final estadoChip = Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: !activa
                        ? Colors.grey.withOpacity(0.15)
                        : (sinCupo
                        ? Colors.orange.withOpacity(0.15)
                        : Colors.green.withOpacity(0.12)),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        !activa
                            ? Icons.pause_circle_outline
                            : (sinCupo
                            ? Icons.error_outline
                            : Icons.check_circle_outline),
                        size: 16,
                        color: !activa
                            ? Colors.grey
                            : (sinCupo ? Colors.orange : Colors.green),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        !activa
                            ? 'Inactiva'
                            : (sinCupo ? 'Sin cupos por el momento' : 'Activa'),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: !activa
                              ? Colors.grey
                              : (sinCupo ? Colors.orange : Colors.green),
                        ),
                      ),
                    ],
                  ),
                );

                final boton = SizedBox(
                  width: compact ? double.infinity : null,
                  child: ElevatedButton.icon(
                    onPressed:
                    puedeSolicitar ? () => _solicitarClase(c) : null,
                    icon: const Icon(Icons.send_rounded, size: 18),
                    label: Text(
                      sinCupo
                          ? 'Sin cupos por el momento'
                          : 'Solicitar lugar',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryBlue,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: compact ? 8 : 12,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                  ),
                );

                if (compact) {
                  // 📱 Pantalla chica: estado arriba, botón abajo
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      estadoChip,
                      const SizedBox(height: 8),
                      boton,
                    ],
                  );
                } else {
                  // 📱 Normal: en fila
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      estadoChip,
                      const SizedBox(width: 8),
                      boton,
                    ],
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F9FB),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: true,
        iconTheme: const IconThemeData(color: _primaryBlue),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.menu_book_rounded, color: _primaryBlue, size: 24),
            SizedBox(width: 8),
            Text(
              'Clases disponibles',
              style: TextStyle(
                color: _primaryBlue,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.1,
                fontSize: 19,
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
          child: FutureBuilder<List<ClaseRegularizacionLite>>(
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
                  children: const [
                    SizedBox(height: 80),
                    Center(
                      child: Text(
                        'Error al cargar las clases.',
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

              final all = snap.data ?? [];
              final list = all.where((c) => c.activo).toList();

              if (list.isEmpty) {
                return ListView(
                  children: const [
                    SizedBox(height: 80),
                    Center(
                      child: Text(
                        'No hay clases activas por ahora',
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
                itemBuilder: (_, i) => _tile(context, list[i]),
              );
            },
          ),
        ),
      ),
    );
  }
}
