import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'servicio_list_page.dart';
import 'estadias_reportes_interes_page.dart';

class EstadiasHome extends StatefulWidget {
  const EstadiasHome({Key? key}) : super(key: key);

  @override
  State<EstadiasHome> createState() => _EstadiasHomeState();
}

class _EstadiasHomeState extends State<EstadiasHome> {
  final Color primaryColor = const Color(0xFF007A9E);
  final Color backgroundColor = const Color(0xFFF3F9FB);

  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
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
    await AuthService().logout();
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isSmall = width < 360;

    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: primaryColor),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.apartment_rounded,
              color: primaryColor,
              size: isSmall ? 24 : 26,
            ),
            const SizedBox(width: 8),
            Text(
              'Panel de Estadías',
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

      body: SingleChildScrollView(
        padding: EdgeInsets.all(isSmall ? 14 : 16),
        child: Column(
          children: [
            // GRID RESPONSIVE
            LayoutBuilder(
              builder: (context, constraints) {
                final tiny = constraints.maxWidth < 360;
                final crossCount = tiny ? 1 : 2;

                return GridView.count(
                  crossAxisCount: crossCount,
                  crossAxisSpacing: tiny ? 14 : 20,
                  mainAxisSpacing: tiny ? 14 : 20,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildCard(
                      icon: Icons.business_rounded,
                      title: "Empresas",
                      subtitle: "Gestión y registro",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => ServicioListPage()),
                        );
                      },
                    ),
                    _buildCard(
                      icon: Icons.bar_chart_rounded,
                      title: "Reportes",
                      subtitle: "Interés por empresa",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const EstadiasReportesInteresPage(),
                          ),
                        );
                      },
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 25),

            // CALENDARIO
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
                      fontSize: isSmall ? 16 : 18,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF007A9E),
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

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // =============================== DRAWER ===============================
  Drawer _buildDrawer(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isSmall = width < 360;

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
                    Icons.work_outline,
                    color: Colors.white,
                    size: isSmall ? 38 : 42,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'UNISERVICES',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isSmall ? 19 : 21,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ),

          _drawerItem(
            icon: Icons.business,
            label: "Empresas",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ServicioListPage()),
              );
            },
          ),
          _drawerItem(
            icon: Icons.bar_chart_rounded,
            label: "Reportes",
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const EstadiasReportesInteresPage(),
                ),
              );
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
      leading: Icon(icon, color: primaryColor),
      title: Text(
        label,
        style: const TextStyle(
          color: Colors.black87,
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
      onTap: onTap,
      hoverColor: const Color(0xFFE0F7FA),
    );
  }

  // ----------------------------- CARDS -----------------------------
  Widget _buildCard({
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
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(0.1),
              blurRadius: 10,
              spreadRadius: 1,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(isSmall ? 14 : 18),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: primaryColor, size: isSmall ? 34 : 42),
              const SizedBox(height: 10),
              Text(
                title,
                style: TextStyle(
                  color: primaryColor,
                  fontSize: isSmall ? 16 : 18,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: isSmall ? 12 : 13,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ----------------------- CALENDARIO -----------------------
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
            const Text(
              '',
            ),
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
