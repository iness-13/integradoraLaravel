import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:uniserver/models/servicio_model.dart';
import 'package:uniserver/services/servicio_service.dart';
import 'package:uniserver/services/auth_service.dart';
import 'package:uniserver/models/user_model.dart';
import 'package:uniserver/config.dart';

class ServicioListPageAlumno extends StatefulWidget {
  const ServicioListPageAlumno({Key? key}) : super(key: key);

  @override
  State<ServicioListPageAlumno> createState() =>
      _ServicioListPageAlumnoState();
}

class _ServicioListPageAlumnoState extends State<ServicioListPageAlumno> {
  final ServicioService service = ServicioService();
  final AuthService _auth = AuthService();

  late Future<List<Servicio>> _future;

  UserModel? _user;
  bool _cargandoUsuario = true;

  static const Color _primaryBlue = Color(0xFF007A9E);

  @override
  void initState() {
    super.initState();
    _initPantalla();
  }

  Future<void> _initPantalla() async {
    // 1) Cargar alumno logueado
    final u = await _auth.getUserFromStorage();
    if (!mounted) return;

    setState(() {
      _user = u;
      _cargandoUsuario = false;
    });

    // 2) Cargar servicios
    _load();
  }

  void _load() {
    setState(() {
      _future = service.getServicios();
    });
  }

  Future<void> _refresh() async {
    _load();
  }

  // ============================
  //   NOTIFICACIÓN TOP BAR
  // ============================
  void _showTopMessage(String message, {bool error = false}) {
    if (!mounted) return;
    final width = MediaQuery.of(context).size.width;
    final isSmall = width < 360;

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.only(top: 12, left: 12, right: 12),
        dismissDirection: DismissDirection.up,
        backgroundColor: error ? Colors.redAccent : _primaryBlue,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: const Duration(seconds: 3),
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
                message,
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

  // ======================================================
  //  REGISTRAR INTERÉS EN UNA EMPRESA
  // ======================================================
  Future<void> _marcarInteres(Servicio s) async {
    if (_user == null || _user!.id == null) {
      _showTopMessage('No se pudo obtener el alumno actual', error: true);
      return;
    }

    try {
      final uri = Uri.parse('${AppConfig.baseUrl}/servicios-interes');

      final resp = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'alumno_id': _user!.id,
          'servicio_id': s.id,
        }),
      );

      if (!mounted) return;

      if (resp.statusCode == 200 || resp.statusCode == 201) {
        _showTopMessage(
          'Tu interés en "${s.empresaOrganizacion}" ha sido registrado ✅',
        );
      } else {
        debugPrint('Error interes (${resp.statusCode}): ${resp.body}');
        _showTopMessage(
          'No se pudo registrar el interés (${resp.statusCode}).',
          error: true,
        );
      }
    } catch (e) {
      if (!mounted) return;
      _showTopMessage('Error al registrar interés: $e', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isSmall = width < 360;

    if (_cargandoUsuario) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: _primaryBlue),
        ),
      );
    }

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
            const Icon(Icons.work_outline, color: _primaryBlue, size: 24),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                "Servicios Sociales / Estadías",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: isSmall ? 17 : 19,
                  letterSpacing: 1.1,
                  color: _primaryBlue,
                ),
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
          child: FutureBuilder<List<Servicio>>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return ListView(
                  children: const [
                    SizedBox(height: 200),
                    Center(
                      child: CircularProgressIndicator(color: _primaryBlue),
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
                        "Error al cargar los servicios",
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
                        "Aún no hay servicios registrados 📋",
                        style: TextStyle(
                          fontSize: 15,
                          color: _primaryBlue,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                );
              }

              return ListView.builder(
                padding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: isSmall ? 10 : 16,
                ),
                itemCount: list.length,
                itemBuilder: (context, i) {
                  final s = list[i];
                  final imageUrl = s.imagenUrl(ServicioService.baseStorageUrl);

                  final cardImageSize = isSmall ? 60.0 : 70.0;

                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: Card(
                      elevation: 5,
                      shadowColor: _primaryBlue.withOpacity(0.20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: BorderSide(
                          color: _primaryBlue.withOpacity(0.18),
                        ),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => _mostrarDetalles(context, s),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: isSmall ? 12 : 16,
                            vertical: isSmall ? 10 : 14,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: imageUrl != null
                                    ? Image.network(
                                  imageUrl,
                                  width: cardImageSize,
                                  height: cardImageSize,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      _logoPlaceholder(cardImageSize),
                                )
                                    : _logoPlaceholder(cardImageSize),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      s.empresaOrganizacion,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: isSmall ? 14 : 16,
                                        fontWeight: FontWeight.bold,
                                        color: _primaryBlue,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    _itemDetalle(
                                      context,
                                      icon: Icons.work_outline_rounded,
                                      label: "Giro:",
                                      value: s.giro,
                                    ),
                                    _itemDetalle(
                                      context,
                                      icon: Icons.laptop_mac_rounded,
                                      label: "Modalidad:",
                                      value:
                                      s.modalidad ?? "No especificado",
                                    ),
                                    _itemDetalle(
                                      context,
                                      icon: Icons.phone_rounded,
                                      label: "Teléfono:",
                                      value:
                                      s.telefono ?? "No registrado",
                                    ),
                                    _itemDetalle(
                                      context,
                                      icon: Icons.email_outlined,
                                      label: "Correo:",
                                      value:
                                      s.correo ?? "No registrado",
                                    ),
                                  ],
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
            },
          ),
        ),
      ),
    );
  }

  // ===================================================================
  //  MODAL DETALLE
  // ===================================================================
  void _mostrarDetalles(BuildContext context, Servicio s) {
    final imageUrl = s.imagenUrl(ServicioService.baseStorageUrl);

    showDialog(
      context: context,
      builder: (context) {
        final size = MediaQuery.of(context).size;
        final isSmall = size.width < 360;

        final dialogWidth = size.width * (isSmall ? 0.95 : 0.92);
        final dialogHeight = size.height * (isSmall ? 0.9 : 0.85);

        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: dialogWidth,
              height: dialogHeight,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: _primaryBlue,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 14),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(60),
                          child: imageUrl != null
                              ? Image.network(
                            imageUrl,
                            width: isSmall ? 90 : 110,
                            height: isSmall ? 90 : 110,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: isSmall ? 90 : 110,
                              height: isSmall ? 90 : 110,
                              color: Colors.white.withOpacity(0.1),
                              child: const Icon(
                                Icons.business_center_rounded,
                                size: 60,
                                color: Colors.white,
                              ),
                            ),
                          )
                              : Container(
                            width: isSmall ? 90 : 110,
                            height: isSmall ? 90 : 110,
                            color: Colors.white.withOpacity(0.1),
                            child: const Icon(
                              Icons.business_center_rounded,
                              size: 60,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            s.empresaOrganizacion,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: isSmall ? 18 : 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.28),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            s.modalidad ?? "Sin modalidad",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: isSmall ? 12 : 13,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),

                  // Contenido scroll
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        18,
                        18,
                        18,
                        isSmall ? 8 : 10,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _dato(context, Icons.storefront, "Nombre comercial",
                              s.nombreComercial),
                          _dato(context, Icons.person, "Contacto",
                              s.nombreContacto),
                          _dato(context, Icons.phone, "Teléfono",
                              s.telefono),
                          _dato(context, Icons.email, "Correo", s.correo),
                          _dato(context, Icons.home, "Domicilio",
                              s.domicilio),
                          _dato(context, Icons.map, "Estado", s.estado),
                          _dato(context, Icons.location_city,
                              "Municipio / Delegación",
                              s.municipioDelegacion),
                          _dato(context, Icons.school, "Nivel académico",
                              s.nivelAcademico),
                          _dato(context, Icons.assignment_ind,
                              "Perfil requerido", s.perfilRequerido),
                          _dato(context, Icons.access_time, "Horarios",
                              s.horarios),
                          _dato(context, Icons.description, "Descripción",
                              s.descripcion),

                          const SizedBox(height: 18),

                          Center(
                            child: ElevatedButton.icon(
                              onPressed: () => _marcarInteres(s),
                              icon: const Icon(Icons.favorite_border),
                              label: const Text('Me interesa esta empresa'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _primaryBlue,
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: isSmall ? 8 : 10,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 10),

                          Center(
                            child: TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text(
                                "Cerrar vista",
                                style: TextStyle(
                                  fontSize: isSmall ? 14 : 16,
                                  color: _primaryBlue,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _logoPlaceholder(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _primaryBlue.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Icon(
        Icons.business_center_rounded,
        size: 30,
        color: _primaryBlue,
      ),
    );
  }
}

// =========================================================
// WIDGETS REUTILIZABLES (RESPONSIVOS)
// =========================================================

Widget _dato(
    BuildContext context,
    IconData icon,
    String label,
    String? valor,
    ) {
  if (valor == null || valor.isEmpty) return const SizedBox();

  final width = MediaQuery.of(context).size.width;
  final isSmall = width < 360;

  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: const Color(0xFF007A9E),
          size: isSmall ? 18 : 20,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "$label:",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: isSmall ? 13 : 14,
                ),
              ),
              Text(
                valor,
                style: TextStyle(
                  fontSize: isSmall ? 13 : 14,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget _itemDetalle(
    BuildContext context, {
      required IconData icon,
      required String label,
      required String value,
    }) {
  final width = MediaQuery.of(context).size.width;
  final isSmall = width < 360;

  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.circle,
          size: 6,
          color: Color(0xFF007A9E),
        ),
        const SizedBox(width: 4),
        Icon(
          icon,
          size: isSmall ? 14 : 16,
          color: const Color(0xFF007A9E),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: TextStyle(
                fontSize: isSmall ? 12 : 13,
                color: Colors.black87,
              ),
              children: [
                TextSpan(
                  text: "$label ",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(text: value),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
