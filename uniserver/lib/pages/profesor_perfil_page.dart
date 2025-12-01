// lib/pages/profesor_perfil_page.dart
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

// ✅ imports de las pantallas a las que llevan los atajos
import 'profesor_mis_clases_page.dart';
import 'profesor_solicitudes_page.dart';
import 'profesor_asistencias_page.dart';

class ProfesorPerfilPage extends StatefulWidget {
  const ProfesorPerfilPage({Key? key}) : super(key: key);

  @override
  State<ProfesorPerfilPage> createState() => _ProfesorPerfilPageState();
}

class _ProfesorPerfilPageState extends State<ProfesorPerfilPage> {
  static const Color _primaryBlue = Color(0xFF007A9E);
  static const Color _backgroundColor = Color(0xFFF3F9FB);

  final AuthService _auth = AuthService();

  UserModel? _user;
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarUsuario();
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

  Future<void> _cargarUsuario() async {
    try {
      final u = await _auth.getUserFromStorage();
      if (!mounted) return;
      setState(() {
        _user = u;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _cargando = false;
      });
      _showTopMessage('Error al cargar perfil: $e', success: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isSmall = width < 360;

    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: _primaryBlue),
        centerTitle: true,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.person_rounded, color: _primaryBlue, size: 24),
            const SizedBox(width: 8),
            Text(
              'Mi perfil',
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
      body: _cargando
          ? const Center(
        child: CircularProgressIndicator(color: _primaryBlue),
      )
          : (_user == null
          ? const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text(
            'No se pudo cargar la información del profesor.',
            style: TextStyle(
              color: _primaryBlue,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ====== Tarjeta principal ======
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: isSmall ? 12 : 16,
                vertical: isSmall ? 16 : 20,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                BorderRadius.circular(isSmall ? 18 : 22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: isSmall ? 34 : 40,
                    backgroundColor:
                    _primaryBlue.withOpacity(0.15),
                    child: Text(
                      (_user!.name.isNotEmpty
                          ? _user!.name[0]
                          : 'P')
                          .toUpperCase(),
                      style: TextStyle(
                        fontSize: isSmall ? 30 : 34,
                        fontWeight: FontWeight.bold,
                        color: _primaryBlue,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _user!.name,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: isSmall ? 18 : 20,
                      fontWeight: FontWeight.bold,
                      color: _primaryBlue,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _user!.email ?? '',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: _primaryBlue.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      _user!.rol?.toUpperCase() ?? 'PROFESOR',
                      style: const TextStyle(
                        color: _primaryBlue,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ====== Detalles (sin ID) ======
            _infoCard(
              icon: Icons.badge_rounded,
              title: 'Nombre completo',
              value: _user!.name,
            ),
            _infoCard(
              icon: Icons.email_rounded,
              title: 'Correo electrónico',
              value: _user!.email ?? 'No registrado',
            ),
            _infoCard(
              icon: Icons.school_rounded,
              title: 'Rol en la plataforma',
              value: _user!.rol ?? 'Profesor',
            ),

            const SizedBox(height: 20),

            // ====== ATAJOS ======
            Container(
              padding: const EdgeInsets.all(16),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Atajos',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _primaryBlue,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _shortcutTile(
                    icon: Icons.class_rounded,
                    title: 'Ver mis clases',
                    subtitle:
                    'Consulta las clases de regularización que tienes asignadas',
                    onTap: () {
                      final id = _user?.id;
                      if (id == null) return;
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProfesorMisClasesPage(
                            profesorId: id,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  _shortcutTile(
                    icon: Icons.group_rounded,
                    title: 'Registrar asistencias',
                    subtitle:
                    'Pasa lista de tus alumnos en cada sesión',
                    onTap: () {
                      final id = _user?.id;
                      if (id == null) return;
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProfesorAsistenciasPage(
                            profesorId: id,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  _shortcutTile(
                    icon: Icons.group_add_rounded,
                    title: 'Revisar solicitudes',
                    subtitle:
                    'Acepta o rechaza solicitudes de tus alumnos',
                    onTap: () {
                      final id = _user?.id;
                      if (id == null) return;
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProfesorSolicitudesPage(
                            profesorId: id,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ====== Texto informativo ======
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline,
                    color: _primaryBlue,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Estos datos corresponden a tu cuenta actual en UNISERVICES. '
                          'Si necesitas actualizar tu información, contacta al área administrativa.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      )),
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: _primaryBlue),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: _primaryBlue,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _shortcutTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: _primaryBlue.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: _primaryBlue, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _primaryBlue,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: _primaryBlue,
            ),
          ],
        ),
      ),
    );
  }
}
