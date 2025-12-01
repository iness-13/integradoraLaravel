import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'admin_crud.dart';
import 'materias_crud.dart';
import 'servicio_list_page.dart';
import 'clase_regularizacion_list_page.dart';

class AdminHome extends StatefulWidget {
  const AdminHome({Key? key}) : super(key: key);

  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  final AuthService _auth = AuthService();

  // PageController para el PageView del calendario (inicia en el mes actual)
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    // inicializa en el mes actual (0-indexed)
    _pageController = PageController(
      initialPage: now.month - 1,
      viewportFraction: 0.98,
    );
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

  void _goToCrud(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AdminCrudPage()),
    );
  }

  void _goToMaterias(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const MateriasCrudPage()),
    );
  }

  void _goToEmpresas(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ServicioListPage()),
    );
  }

  void _goToClases(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ClaseRegularizacionListPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final bool isSmall = width < 360;
    final bool isVerySmall = width < 380;

    final primaryColor = const Color(0xFF007A9E);

    return Scaffold(
      backgroundColor: const Color(0xFFF3F9FB),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: true,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.admin_panel_settings_rounded,
              color: primaryColor,
              size: isSmall ? 24 : 26,
            ),
            const SizedBox(width: 8),
            Text(
              'Panel Administrador',
              style: TextStyle(
                color: primaryColor,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
                fontSize: isSmall ? 18 : 20,
              ),
            ),
          ],
        ),
      ),
      drawer: _buildDrawer(context),

      // *************************************************************
      // *********************   BODY   ******************************
      // *************************************************************
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE8F8F5), Color(0xFFECF9FA)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(isSmall ? 16 : 20),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // ================== GRID VIEW ==========================
                      GridView.count(
                        crossAxisCount: isVerySmall ? 1 : 2,
                        crossAxisSpacing: isVerySmall ? 14 : 18,
                        mainAxisSpacing: isVerySmall ? 14 : 18,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          _menuCard(
                            icon: Icons.people_outline,
                            title: "Usuarios",
                            subtitle: "Gestión completa",
                            onTap: () => _goToCrud(context),
                          ),
                          _menuCard(
                            icon: Icons.book_outlined,
                            title: "Materias",
                            subtitle: "Gestión completa",
                            onTap: () => _goToMaterias(context),
                          ),
                          _menuCard(
                            icon: Icons.business_center_outlined,
                            title: "Empresas",
                            subtitle: "Vinculación y estadías",
                            onTap: () => _goToEmpresas(context),
                          ),
                          _menuCard(
                            icon: Icons.class_outlined,
                            title: "Clases",
                            subtitle: "Profesores y horarios",
                            onTap: () => _goToClases(context),
                          ),
                        ],
                      ),

                      const SizedBox(height: 25),

                      // ================= CALENDARIO ==========================
                      Container(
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
                            Text(
                              "Calendario",
                              style: TextStyle(
                                fontSize: isSmall ? 17 : 18,
                                fontWeight: FontWeight.bold,
                                color: primaryColor,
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
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // *************************************************************
  // *******************   DRAWER   ******************************
  // *************************************************************
  Drawer _buildDrawer(BuildContext context) {
    final primaryColor = const Color(0xFF007A9E);

    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
                children: const [
                  Icon(Icons.school_rounded, color: Colors.white, size: 40),
                  SizedBox(height: 10),
                  Text(
                    'UNISERVICES',
                    style: TextStyle(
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
            icon: Icons.dashboard_outlined,
            label: "Inicio",
            onTap: () => Navigator.pop(context),
          ),
          _drawerItem(
            icon: Icons.people,
            label: "Usuarios",
            onTap: () {
              Navigator.pop(context);
              _goToCrud(context);
            },
          ),
          _drawerItem(
            icon: Icons.book,
            label: "Materias",
            onTap: () {
              Navigator.pop(context);
              _goToMaterias(context);
            },
          ),
          _drawerItem(
            icon: Icons.business,
            label: "Empresas",
            onTap: () {
              Navigator.pop(context);
              _goToEmpresas(context);
            },
          ),
          _drawerItem(
            icon: Icons.class_,
            label: "Clases",
            onTap: () {
              Navigator.pop(context);
              _goToClases(context);
            },
          ),
          const Spacer(),
          Divider(color: Colors.grey.shade300),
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
      leading: Icon(icon, color: const Color(0xFF007A9E)),
      title: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF007A9E),
          fontWeight: FontWeight.w600,
        ),
      ),
      onTap: onTap,
      hoverColor: const Color(0xFFE0F7FA),
    );
  }

  Widget _menuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    const primaryColor = Color(0xFF007A9E);

    return GestureDetector(
      onTap: onTap,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 180;

          final iconSize = compact ? 30.0 : 38.0;
          final titleSize = compact ? 15.0 : 17.0;
          final subtitleSize = compact ? 12.0 : 13.0;
          final paddingAll = compact ? 14.0 : 16.0;

          return Container(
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
              border: Border.all(
                color: primaryColor.withOpacity(0.3),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.all(paddingAll),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: primaryColor, size: iconSize),
                  const SizedBox(height: 10),
                  Text(
                    title,
                    style: TextStyle(
                      color: primaryColor,
                      fontSize: titleSize,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: subtitleSize,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // *************************************************************
  // ********************   CALENDARIO   *************************
  // *************************************************************

  Widget _buildCalendar(BuildContext context, int monthIndex) {
    final now = DateTime.now();
    final year = now.year;
    final month = monthIndex + 1;

    final width = MediaQuery.of(context).size.width;
    final bool isSmall = width < 360;

    final firstDay = DateTime(year, month, 1);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final startWeekday = firstDay.weekday; // 1(Lun) .. 7(Dom)

    // =============== CUATRIMESTRE QUE CONTIENE LA FECHA ACTUAL ============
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

    // =============== SEMANA ACTUAL (1..15) RELATIVA AL CUATRIMESTRE ACTUAL ============
    int diffDaysNow = now.difference(currentCuatriStart).inDays + 1;
    int currentWeek = (diffDaysNow <= 0) ? 1 : ((diffDaysNow / 7).ceil());
    if (currentWeek < 1) currentWeek = 1;
    if (currentWeek > 15) currentWeek = 15;

    // =============== CABECERA DÍAS (L M M J V S D) ==================
    final weekDayHeaders = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

    // =============== GRID DE DÍAS ==================
    List<Widget> dayWidgets = [];

    // espacios vacíos antes del día 1 (startWeekday: 1=Lunes)
    for (int i = 1; i < startWeekday; i++) {
      dayWidgets.add(Container());
    }

    for (int day = 1; day <= daysInMonth; day++) {
      DateTime thisDay = DateTime(year, month, day);

      // calcular la semana de este día respecto al inicio del cuatrimestre que contiene la FECHA ACTUAL
      int d = thisDay.difference(currentCuatriStart).inDays + 1;
      int weekOfDay = (d <= 0) ? 0 : ((d / 7).ceil());

      // sólo consideramos semanas dentro de 1..15 (si está fuera, no se resalta)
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
              fontSize: isSmall ? 11 : 12,
              fontWeight: isCurrentWeek ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
      );
    }

    // ============ UI FINAL ============
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(isSmall ? 10 : 12),
        child: Column(
          children: [
            Text(
              currentCuatriName,
              style: TextStyle(
                fontSize: isSmall ? 14 : 15,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF007A9E),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Semana $currentWeek de 15",
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: isSmall ? 12 : 13,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "${_monthName(month)} $year",
              style: TextStyle(
                fontSize: isSmall ? 16 : 17,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF007A9E),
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
                        fontSize: isSmall ? 11 : 12,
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
