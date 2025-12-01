// lib/pages/alumno_home.dart
import 'package:flutter/material.dart';

// IMPORTS DE PAGES
import 'package:uniserver/pages/servicio_list_page_alumno.dart';
import 'package:uniserver/pages/alumno_clases_disponibles_page.dart';
import 'package:uniserver/pages/alumno_clases_aceptadas_page.dart';
import 'package:uniserver/pages/alumno_perfil_page.dart'; // 👈 PERFIL

// IMPORTS DE SERVICES / MODELOS
import 'package:uniserver/services/auth_service.dart';
import 'package:uniserver/models/user_model.dart';

class AlumnoHome extends StatefulWidget {
  const AlumnoHome({Key? key}) : super(key: key);

  @override
  State<AlumnoHome> createState() => _AlumnoHomeState();
}

class _AlumnoHomeState extends State<AlumnoHome> {
  final AuthService _auth = AuthService();

  late final PageController _pageController;

  final Color azulPrincipal = const Color(0xFF007A9E);

  UserModel? _user;
  bool _cargandoUsuario = true;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _pageController = PageController(
      initialPage: now.month - 1,
      viewportFraction: 0.98,
    );
    _cargarUsuario();
  }

  Future<void> _cargarUsuario() async {
    final u = await _auth.getUserFromStorage();
    setState(() {
      _user = u;
      _cargandoUsuario = false;
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _logout(BuildContext context) async {
    await _auth.logout();
    Navigator.pushReplacementNamed(context, '/login');
  }

  void _irAClasesDisponibles() {
    if (_user == null || _user!.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo obtener el alumno actual'),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AlumnoClasesDisponiblesPage(
          alumnoId: _user!.id!,
        ),
      ),
    );
  }

  void _irAMisClasesAceptadas() {
    if (_user == null || _user!.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo obtener el alumno actual'),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AlumnoClasesAceptadasPage(
          alumnoId: _user!.id!,
        ),
      ),
    );
  }

  void _irAMiPerfil() {
    if (_user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo obtener el alumno actual'),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AlumnoPerfilPage(user: _user!),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_cargandoUsuario) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final width = MediaQuery.of(context).size.width;
    final isSmall = width < 360;
    // en pantallas muy angostas, mostramos 1 card por fila
    final useSingleColumnGrid = width < 380;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F9FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: azulPrincipal),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.school_rounded,
                color: azulPrincipal, size: isSmall ? 24 : 26),
            const SizedBox(width: 8),
            Text(
              'Panel Alumno',
              style: TextStyle(
                color: azulPrincipal,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
                fontSize: isSmall ? 18 : 20,
              ),
            ),
          ],
        ),
      ),
      drawer: _buildDrawer(context, isSmall),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(isSmall ? 16 : 20),
          child: Column(
            children: [
              if (_user != null) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Hola, ${_user!.name}',
                    style: TextStyle(
                      color: azulPrincipal,
                      fontSize: isSmall ? 16 : 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // ================= GRID =======================
              GridView.count(
                crossAxisCount: useSingleColumnGrid ? 1 : 2,
                shrinkWrap: true,
                crossAxisSpacing: 18,
                mainAxisSpacing: 18,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: useSingleColumnGrid ? 2.5 : 1.1,
                children: [
                  _menuCard(
                    context,
                    icon: Icons.menu_book_rounded,
                    title: "Mis Clases",
                    subtitle: "Consulta y asiste",
                    onTap: _irAMisClasesAceptadas,
                  ),
                  _menuCard(
                    context,
                    icon: Icons.menu_book_rounded,
                    title: "Inscripciones",
                    subtitle: "Consulta e inscríbete",
                    onTap: _irAClasesDisponibles,
                  ),
                  _menuCard(
                    context,
                    icon: Icons.business_outlined,
                    title: "Empresas",
                    subtitle: "Catálogo de estadías",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ServicioListPageAlumno(),
                        ),
                      );
                    },
                  ),
                  _menuCard(
                    context,
                    icon: Icons.account_circle_outlined,
                    title: "Mi Perfil",
                    subtitle: "Datos y progreso",
                    onTap: _irAMiPerfil,
                  ),
                ],
              ),

              const SizedBox(height: 25),

              // ================= CALENDARIO =======================
              Container(
                padding: EdgeInsets.all(isSmall ? 12 : 16),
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
                    Text(
                      "Calendario",
                      style: TextStyle(
                        fontSize: isSmall ? 16 : 18,
                        fontWeight: FontWeight.bold,
                        color: azulPrincipal,
                      ),
                    ),
                    const SizedBox(height: 10),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        // Escalamos la altura según el ancho disponible
                        final height = constraints.maxWidth *
                            (isSmall ? 0.95 : 1.05);
                        return SizedBox(
                          height: height,
                          child: PageView.builder(
                            controller: _pageController,
                            itemCount: 12,
                            itemBuilder: (context, i) =>
                                _buildCalendar(context, i),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ================= LOGOUT =======================
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _logout(context),
                  icon: const Icon(Icons.logout, color: Colors.white),
                  label: Text(
                    'Cerrar sesión',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontSize: isSmall ? 14 : 15,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    padding: EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: isSmall ? 12 : 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==============   CARD DEL MENÚ   =======================
  Widget _menuCard(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String subtitle,
        required VoidCallback onTap,
      }) {
    final width = MediaQuery.of(context).size.width;
    final isSmall = width < 360;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: azulPrincipal.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: EdgeInsets.all(isSmall ? 12 : 16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: azulPrincipal,
              size: isSmall ? 32 : 38,
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(
                color: azulPrincipal,
                fontSize: isSmall ? 15 : 17,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: isSmall ? 12 : 13,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // =================   DRAWER   ===========================
  Drawer _buildDrawer(BuildContext context, bool isSmall) {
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
                  Icon(
                    Icons.school_rounded,
                    color: Colors.white,
                    size: isSmall ? 34 : 40,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'UNISERVICES',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isSmall ? 18 : 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ),

          _drawerItem(
            icon: Icons.menu_book_rounded,
            label: "Mis Clases",
            isSmall: isSmall,
            onTap: () {
              Navigator.pop(context);
              _irAMisClasesAceptadas();
            },
          ),

          _drawerItem(
            icon: Icons.menu_book_rounded,
            label: "Inscripciones",
            isSmall: isSmall,
            onTap: () {
              Navigator.pop(context);
              _irAClasesDisponibles();
            },
          ),

          _drawerItem(
            icon: Icons.business,
            label: "Empresas",
            isSmall: isSmall,
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ServicioListPageAlumno(),
                ),
              );
            },
          ),

          _drawerItem(
            icon: Icons.account_circle_outlined,
            label: "Mi Perfil",
            isSmall: isSmall,
            onTap: () {
              Navigator.pop(context);
              _irAMiPerfil();
            },
          ),

          const Spacer(),

          Divider(color: Colors.grey.shade300),

          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: Text(
              "Cerrar sesión",
              style: TextStyle(
                color: Colors.redAccent,
                fontSize: isSmall ? 14 : 15,
              ),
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
    required bool isSmall,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: azulPrincipal, size: isSmall ? 22 : 24),
      title: Text(
        label,
        style: TextStyle(
          color: azulPrincipal,
          fontWeight: FontWeight.w600,
          fontSize: isSmall ? 14 : 15,
        ),
      ),
      onTap: onTap,
      hoverColor: const Color(0xFFE0F7FA),
    );
  }

  // ==================== CALENDARIO ========================
  Widget _buildCalendar(BuildContext context, int monthIndex) {
    final width = MediaQuery.of(context).size.width;
    final isSmall = width < 360;

    final now = DateTime.now();
    final year = now.year;
    final month = monthIndex + 1;

    final firstDay = DateTime(year, month, 1);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final startWeekday = firstDay.weekday;

    DateTime cuatriStart;
    String cuatriName;

    if (now.month <= 4) {
      cuatriStart = DateTime(year, 1, 1);
      cuatriName = "Enero - Abril";
    } else if (now.month <= 8) {
      cuatriStart = DateTime(year, 5, 1);
      cuatriName = "Mayo - Agosto";
    } else {
      cuatriStart = DateTime(year, 9, 1);
      cuatriName = "Septiembre - Diciembre";
    }

    int dNow = now.difference(cuatriStart).inDays + 1;
    int currentWeek = (dNow <= 0) ? 1 : ((dNow / 7).ceil());
    currentWeek = currentWeek.clamp(1, 15);

    final weekHeaders = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

    List<Widget> days = [];

    for (int i = 1; i < startWeekday; i++) {
      days.add(Container());
    }

    for (int day = 1; day <= daysInMonth; day++) {
      final thisDay = DateTime(year, month, day);
      int diff = thisDay.difference(cuatriStart).inDays + 1;
      int weekOfDay = (diff <= 0) ? 0 : ((diff / 7).ceil());
      bool isCurrentWeek = (weekOfDay == currentWeek);

      days.add(
        Container(
          decoration: BoxDecoration(
            color: isCurrentWeek ? const Color(0xFFB2EBF2) : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isCurrentWeek ? azulPrincipal : Colors.grey.shade300,
              width: isCurrentWeek ? 2 : 1,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            "$day",
            style: TextStyle(
              color: azulPrincipal,
              fontWeight: isCurrentWeek ? FontWeight.bold : FontWeight.normal,
              fontSize: isSmall ? 11 : 13,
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
        padding: EdgeInsets.all(isSmall ? 10 : 12),
        child: Column(
          children: [
            Text(
              cuatriName,
              style: TextStyle(
                fontSize: isSmall ? 13 : 15,
                fontWeight: FontWeight.bold,
                color: azulPrincipal,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Semana $currentWeek de 15",
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: isSmall ? 11 : 13,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "${_monthName(month)} $year",
              style: TextStyle(
                fontSize: isSmall ? 15 : 17,
                fontWeight: FontWeight.bold,
                color: azulPrincipal,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: weekHeaders
                  .map(
                    (e) => Expanded(
                  child: Center(
                    child: Text(
                      e,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w600,
                        fontSize: isSmall ? 11 : 12,
                      ),
                    ),
                  ),
                ),
              )
                  .toList(),
            ),
            const SizedBox(height: 8),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 7,
              childAspectRatio: isSmall ? 1.0 : 1.15,
              children: days,
            ),
          ],
        ),
      ),
    );
  }

  String _monthName(int m) {
    const meses = [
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
    return meses[m - 1];
  }
}
