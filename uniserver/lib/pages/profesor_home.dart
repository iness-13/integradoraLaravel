import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

import 'profesor_mis_clases_page.dart';
import 'profesor_solicitudes_page.dart';
import 'profesor_asistencias_page.dart';
import 'profesor_perfil_page.dart';

class ProfesorHome extends StatefulWidget {
  const ProfesorHome({Key? key}) : super(key: key);

  @override
  State<ProfesorHome> createState() => _ProfesorHomeState();
}

class _ProfesorHomeState extends State<ProfesorHome>
    with SingleTickerProviderStateMixin {
  final AuthService _auth = AuthService();

  late AnimationController _controller;
  late Animation<double> _fadeAnim;

  final Color primaryColor = const Color(0xFF007A9E);
  final Color backgroundColor = const Color(0xFFF3F9FB);

  late final PageController _pageController;

  UserModel? _user;
  int? _profesorId;
  bool _cargandoUsuario = true;

  @override
  void initState() {
    super.initState();

    _controller =
    AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat(reverse: true);

    _fadeAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    final now = DateTime.now();
    _pageController = PageController(
      initialPage: now.month - 1,
      viewportFraction: 0.98,
    );

    _cargarUsuario();
  }

  // ========= Banner superior =========
  void _showTopMessage(String message, {bool success = true}) {
    final overlay = Overlay.of(context);
    if (overlay == null) return;

    final bg = success ? primaryColor : Colors.redAccent;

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
        _profesorId = u?.id;
        _cargandoUsuario = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _cargandoUsuario = false;
      });
      _showTopMessage('Error al obtener usuario: $e', success: false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _logout(BuildContext context) async {
    await _auth.logout();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  void _ensureProfesorIdOrShow() {
    if (_profesorId == null) {
      _showTopMessage(
        'No se pudo obtener tu ID de profesor',
        success: false,
      );
    }
  }

  void _goToMisClases() {
    if (_profesorId == null) {
      _ensureProfesorIdOrShow();
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfesorMisClasesPage(
          profesorId: _profesorId!,
        ),
      ),
    );
  }

  void _goToSolicitudes() {
    if (_profesorId == null) {
      _ensureProfesorIdOrShow();
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfesorSolicitudesPage(
          profesorId: _profesorId!,
        ),
      ),
    );
  }

  void _goToAsistencias() {
    if (_profesorId == null) {
      _ensureProfesorIdOrShow();
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfesorAsistenciasPage(
          profesorId: _profesorId!,
        ),
      ),
    );
  }

  void _goToPerfil() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ProfesorPerfilPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isSmall = width < 360;
    final isTablet = width >= 700;

    final crossAxisCount = isTablet ? 3 : 2;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: primaryColor),
        centerTitle: true,
        title: AnimatedBuilder(
          animation: _fadeAnim,
          builder: (context, _) => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.school_rounded,
                color: primaryColor.withOpacity(_fadeAnim.value),
                size: 26,
              ),
              const SizedBox(width: 8),
              Text(
                "Panel del profesor",
                style: TextStyle(
                  color: primaryColor.withOpacity(_fadeAnim.value),
                  fontSize: isSmall ? 18 : 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
      drawer: _buildDrawer(context),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _cargandoUsuario
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
          child: Column(
            children: [
              if (_user != null) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Hola, ${_user!.name}',
                    style: TextStyle(
                      color: primaryColor,
                      fontSize: isSmall ? 17 : 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              GridView.count(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildCard(
                    icon: Icons.class_rounded,
                    title: "Mis clases",
                    subtitle: "Ver y gestionar",
                    onTap: _goToMisClases,
                  ),
                  _buildCard(
                    icon: Icons.group_rounded,
                    title: "Asistencias",
                    subtitle: "Registrar alumnos",
                    onTap: _goToAsistencias,
                  ),
                  _buildCard(
                    icon: Icons.group_add_rounded,
                    title: "Solicitudes",
                    subtitle: "Revisa las solicitudes",
                    onTap: _goToSolicitudes,
                  ),
                  _buildCard(
                    icon: Icons.person_rounded,
                    title: "Mi perfil",
                    subtitle: "Datos de tu cuenta",
                    onTap: _goToPerfil,
                  ),
                ],
              ),
              const SizedBox(height: 25),
              _calendarContainer(isSmall: isSmall),
            ],
          ),
        ),
      ),
    );
  }

  Drawer _buildDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF007A9E), Color(0xFF00BCD4)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.school_rounded,
                      color: Colors.white, size: 40),
                  const SizedBox(height: 10),
                  Text(
                    _user != null
                        ? "UNISERVICES – ${_user!.name}"
                        : "UNISERVICES – Profesor",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
          _drawerItem(
            icon: Icons.class_,
            label: "Mis clases",
            onTap: () {
              Navigator.pop(context);
              _goToMisClases();
            },
          ),
          _drawerItem(
            icon: Icons.group_rounded,
            label: "Asistencias",
            onTap: () {
              Navigator.pop(context);
              _goToAsistencias();
            },
          ),
          _drawerItem(
            icon: Icons.group_add_rounded,
            label: "Solicitudes",
            onTap: () {
              Navigator.pop(context);
              _goToSolicitudes();
            },
          ),
          _drawerItem(
            icon: Icons.person_rounded,
            label: "Mi perfil",
            onTap: () {
              Navigator.pop(context);
              _goToPerfil();
            },
          ),
          const Spacer(),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: const Text(
              "Cerrar sesión",
              style: TextStyle(color: Colors.redAccent),
            ),
            onTap: () => _logout(context),
          ),
        ],
      ),
    );
  }

  ListTile _drawerItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: primaryColor),
      title: Text(
        label,
        style: const TextStyle(
          color: Colors.black87,
          fontWeight: FontWeight.w600,
        ),
      ),
      onTap: onTap,
      hoverColor: const Color(0xFFE0F7FA),
    );
  }

  Widget _buildCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedBuilder(
        animation: _fadeAnim,
        builder: (context, _) => Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: primaryColor.withOpacity(0.15),
                blurRadius: 10,
                spreadRadius: 1,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: primaryColor, size: 42),
                const SizedBox(height: 10),
                Text(
                  title,
                  style: TextStyle(
                    color: primaryColor.withOpacity(_fadeAnim.value),
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 13,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _calendarContainer({required bool isSmall}) {
    return Container(
      padding: EdgeInsets.all(isSmall ? 14 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            "Calendario",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF007A9E),
            ),
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              return SizedBox(
                height: constraints.maxWidth * 1.05,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: 12,
                  itemBuilder: (context, index) {
                    return _buildCalendar(context, index);
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCalendar(BuildContext context, int monthIndex) {
    final now = DateTime.now();
    final year = now.year;
    final month = monthIndex + 1;

    final firstDay = DateTime(year, month, 1);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final startWeekday = firstDay.weekday;

    DateTime currentCuatriStart;
    String currentCuatriName;
    if (now.month >= 1 && now.month <= 4) {
      currentCuatriStart = DateTime(now.year, 1, 1);
      currentCuatriName = "Enero - Abril";
    } else if (now.month >= 5 && now.month <= 8) {
      currentCuatriStart = DateTime(now.year, 5, 1);
      currentCuatriName = "Mayo - Agosto";
    } else {
      currentCuatriStart = DateTime(now.year, 9, 1);
      currentCuatriName = "Septiembre - Diciembre";
    }

    int diffDaysNow = now.difference(currentCuatriStart).inDays + 1;
    int currentWeek = (diffDaysNow <= 0) ? 1 : ((diffDaysNow / 7).ceil());
    if (currentWeek < 1) currentWeek = 1;
    if (currentWeek > 15) currentWeek = 15;

    final weekDayHeaders = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
    List<Widget> dayWidgets = [];

    for (int i = 1; i < startWeekday; i++) {
      dayWidgets.add(Container());
    }

    for (int day = 1; day <= daysInMonth; day++) {
      DateTime thisDay = DateTime(year, month, day);
      int d = thisDay.difference(currentCuatriStart).inDays + 1;
      int weekOfDay = (d <= 0) ? 0 : ((d / 7).ceil());
      bool isCurrentWeek =
      (weekOfDay >= 1 && weekOfDay <= 15 && weekOfDay == currentWeek);

      dayWidgets.add(
        Container(
          decoration: BoxDecoration(
            color: isCurrentWeek ? const Color(0xFFB2EBF2) : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isCurrentWeek
                  ? const Color(0xFF007A9E)
                  : Colors.grey.shade300,
              width: isCurrentWeek ? 2 : 1,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            '$day',
            style: TextStyle(
              color: const Color(0xFF007A9E),
              fontWeight: isCurrentWeek ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
      );
    }

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              currentCuatriName,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF007A9E),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Semana $currentWeek de 15",
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "${_monthName(month)} $year",
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Color(0xFF007A9E),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: weekDayHeaders.map((h) {
                return Expanded(
                  child: Center(
                    child: Text(
                      h,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 7,
              childAspectRatio: 1.15,
              padding: const EdgeInsets.only(top: 6),
              children: dayWidgets,
            ),
          ],
        ),
      ),
    );
  }

  String _monthName(int month) {
    const months = [
      "Enero",
      "Febrero",
      "Marzo",
      "Abril",
      "Mayo",
      "Junio",
      "Julio",
      "Agosto",
      "Septiembre",
      "Octubre",
      "Noviembre",
      "Diciembre"
    ];
    return months[month - 1];
  }
}
