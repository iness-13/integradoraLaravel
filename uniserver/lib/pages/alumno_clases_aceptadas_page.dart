// lib/pages/alumno_clases_aceptadas_page.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
// 👇 URL global
import 'package:uniserver/config.dart';

class ClaseAceptada {
  final int inscripcionId;
  final String estado;
  final String claseNombre;
  final String? horario;
  final String? lugar;
  final DateTime? fechaInscripcion;

  ClaseAceptada({
    required this.inscripcionId,
    required this.estado,
    required this.claseNombre,
    this.horario,
    this.lugar,
    this.fechaInscripcion,
  });

  factory ClaseAceptada.fromJson(Map<String, dynamic> json) {
    final clase = json['clase'];

    DateTime? _parseDate(dynamic v) {
      if (v == null) return null;
      return DateTime.tryParse(v.toString());
    }

    return ClaseAceptada(
      inscripcionId: json['inscripcion_id'] is int
          ? json['inscripcion_id']
          : int.tryParse(json['inscripcion_id'].toString()) ?? 0,
      estado: (json['estado'] ?? 'pendiente').toString(),
      claseNombre: clase != null
          ? (clase['nombre_clase']?.toString() ?? 'Clase sin nombre')
          : 'Clase #${json['clase_id'] ?? '-'}',
      horario: clase != null ? clase['horario']?.toString() : null,
      lugar: clase != null ? clase['lugar']?.toString() : null,
      fechaInscripcion: _parseDate(json['fecha_inscripcion']),
    );
  }
}

// 👇 ESTA ES LA CLASE QUE TIENE QUE EXISTIR CON ESTE NOMBRE EXACTO
class AlumnoClasesAceptadasPage extends StatefulWidget {
  final int alumnoId;

  const AlumnoClasesAceptadasPage({
    Key? key,
    required this.alumnoId,
  }) : super(key: key);

  @override
  State<AlumnoClasesAceptadasPage> createState() =>
      _AlumnoClasesAceptadasPageState();
}

class _AlumnoClasesAceptadasPageState
    extends State<AlumnoClasesAceptadasPage> {
  static const Color _primaryBlue = Color(0xFF007A9E);

  // 👇 ahora usa AppConfig
  static final String _baseUrl =
      '${AppConfig.baseUrl}/inscripciones_regularizacion';

  late Future<List<ClaseAceptada>> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = _fetchClasesAceptadas();
  }

  Future<void> _refresh() async {
    setState(_load);
  }

  Future<List<ClaseAceptada>> _fetchClasesAceptadas() async {
    final uri = Uri.parse(
      '$_baseUrl?alumno_id=${widget.alumnoId}&estado=aceptada',
    );

    final resp = await http.get(uri);

    if (resp.statusCode != 200) {
      throw Exception('HTTP ${resp.statusCode}: ${resp.body}');
    }

    final body = jsonDecode(resp.body);
    final List<dynamic> data =
    body is List ? body : (body['data'] ?? body);

    return data
        .map((e) => ClaseAceptada.fromJson(
      Map<String, dynamic>.from(e as Map),
    ))
        .toList();
  }

  // =====================================================
  //            NOTIFICACIÓN AZUL ARRIBA (overlay)
  // =====================================================
  void _showTopMessage(
      String message, {
        Color background = _primaryBlue,
        IconData icon = Icons.info_outline,
      }) {
    final overlay = Overlay.of(context);
    if (overlay == null) return;

    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (ctx) {
        final top = MediaQuery.of(ctx).padding.top + 8;
        return Positioned(
          top: top,
          left: 16,
          right: 16,
          child: Material(
            color: Colors.transparent,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: -20, end: 0),
              duration: const Duration(milliseconds: 200),
              builder: (ctx, value, child) {
                return Transform.translate(
                  offset: Offset(0, value),
                  child: child,
                );
              },
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: background,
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
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, color: Colors.white, size: 20),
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
              ),
            ),
          ),
        );
      },
    );

    overlay.insert(entry);

    Future.delayed(const Duration(milliseconds: 2600), () {
      if (entry.mounted) {
        entry.remove();
      }
    });
  }

  // ==========================
  //   ABANDONAR / DAR BAJA
  // ==========================

  Future<void> _abandonarClase(ClaseAceptada c) async {
    try {
      final uri = Uri.parse('$_baseUrl/${c.inscripcionId}');
      final resp = await http.put(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json', // 👈 para forzar respuesta JSON
        },
        body: jsonEncode({
          // usamos uno de los estados que tu backend SÍ acepta
          'estado': 'rechazada',
        }),
      );

      if (!mounted) return;

      // ✅ consideramos éxito cualquier 2xx
      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        _showTopMessage(
          'Has abandonado la clase "${c.claseNombre}".',
          background: _primaryBlue,
          icon: Icons.check_circle_outline,
        );
        _refresh(); // recargar lista (ya no aparecerá porque filtras estado=aceptada)
      } else {
        debugPrint('Error abandonar clase: ${resp.statusCode} - ${resp.body}');
        _showTopMessage(
          'Error al abandonar la clase [${resp.statusCode}].',
          background: Colors.redAccent,
          icon: Icons.error_outline,
        );
      }
    } catch (e) {
      if (!mounted) return;
      debugPrint('Excepción abandonar clase: $e');
      _showTopMessage(
        'Error inesperado al abandonar la clase.',
        background: Colors.redAccent,
        icon: Icons.error_outline,
      );
    }
  }

  Future<void> _confirmAbandonar(ClaseAceptada c) async {
    final res = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Abandonar clase',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: _primaryBlue,
            ),
          ),
          content: Text(
            '¿Estás seguro que deseas abandonar la clase "${c.claseNombre}"?\n\n'
                'Ya no aparecerá en tu lista de clases aceptadas.',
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
              child: const Text('Abandonar'),
            ),
          ],
        );
      },
    );

    if (res == true) {
      await _abandonarClase(c);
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

  Widget _tile(BuildContext context, ClaseAceptada c) {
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
            // Título clase + estado
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: isSmall ? 36 : 42,
                  height: isSmall ? 36 : 42,
                  decoration: BoxDecoration(
                    color: _primaryBlue.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.class_outlined,
                    color: _primaryBlue,
                    size: isSmall ? 22 : 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    c.claseNombre,
                    style: TextStyle(
                      fontSize: isSmall ? 15 : 16,
                      fontWeight: FontWeight.bold,
                      color: _primaryBlue,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(
                        Icons.check_circle_outline,
                        size: 16,
                        color: Colors.green,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Aceptada',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                if (c.horario != null && c.horario!.isNotEmpty)
                  _infoChip(
                    icon: Icons.access_time_rounded,
                    label: c.horario!,
                  ),
                if (c.lugar != null && c.lugar!.isNotEmpty)
                  _infoChip(
                    icon: Icons.location_on_outlined,
                    label: c.lugar!,
                  ),
                if (c.fechaInscripcion != null)
                  _infoChip(
                    icon: Icons.calendar_today_outlined,
                    label:
                    'Inscrito: ${c.fechaInscripcion!.day.toString().padLeft(2, '0')}/${c.fechaInscripcion!.month.toString().padLeft(2, '0')}',
                  ),
              ],
            ),

            const SizedBox(height: 12),

            // Botón de abandonar, responsivo
            LayoutBuilder(
              builder: (ctx, constraints) {
                final compact = constraints.maxWidth < 340;

                final button = OutlinedButton.icon(
                  onPressed: () => _confirmAbandonar(c),
                  icon: const Icon(
                    Icons.exit_to_app_rounded,
                    size: 18,
                    color: Colors.redAccent,
                  ),
                  label: const Text(
                    'Abandonar clase',
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: compact
                        ? const Size.fromHeight(38)
                        : const Size(0, 38),
                    side: const BorderSide(color: Colors.redAccent),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );

                if (compact) {
                  return button; // ocupa ancho completo por minimumSize
                } else {
                  return Align(
                    alignment: Alignment.centerRight,
                    child: button,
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
            Icon(Icons.menu_book_rounded,
                color: _primaryBlue, size: isSmall ? 22 : 24),
            const SizedBox(width: 8),
            Text(
              'Mis clases aceptadas',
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
          child: FutureBuilder<List<ClaseAceptada>>(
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
                        'Error al cargar tus clases.',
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

              final list = snap.data ?? [];

              if (list.isEmpty) {
                return ListView(
                  children: const [
                    SizedBox(height: 80),
                    Center(
                      child: Text(
                        'Aún no tienes clases aceptadas',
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
