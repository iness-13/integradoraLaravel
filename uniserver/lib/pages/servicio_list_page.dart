import 'package:flutter/material.dart';
import 'package:uniserver/models/servicio_model.dart';
import 'package:uniserver/services/servicio_service.dart';
import 'servicio_form_page.dart';

class ServicioListPage extends StatefulWidget {
  const ServicioListPage({Key? key}) : super(key: key);

  @override
  State<ServicioListPage> createState() => _ServicioListPageState();
}

class _ServicioListPageState extends State<ServicioListPage> {
  final ServicioService service = ServicioService();
  late Future<List<Servicio>> _future;

  static const Color _primaryBlue = Color(0xFF007A9E);

  @override
  void initState() {
    super.initState();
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
  //  NOTIFICACIÓN TIPO BANNER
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

  Future<void> _confirmDelete(int id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar servicio'),
        content: const Text('¿Eliminar este servicio social?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Eliminar',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (ok == true) {
      try {
        await service.deleteServicio(id);
        _load();
        _showTopMessage('Servicio eliminado correctamente');
      } catch (e) {
        _showTopMessage('Error al eliminar: $e', error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isSmall = width < 360;
    final cardImageSize = isSmall ? 60.0 : 70.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F9FB),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: true,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.work_outline, color: _primaryBlue, size: 24),
            const SizedBox(width: 8),
            Text(
              "Servicios Sociales",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: isSmall ? 18 : 19,
                letterSpacing: 1.1,
                color: _primaryBlue,
              ),
            ),
          ],
        ),
        iconTheme: const IconThemeData(color: _primaryBlue),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final created = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ServicioFormPage()),
          );
          if (created == true) _load();
        },
        backgroundColor: _primaryBlue,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Nuevo servicio',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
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
                  children: [
                    const SizedBox(height: 80),
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Error al cargar servicios',
                              style: TextStyle(
                                color: Colors.redAccent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${snap.error}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.black87,
                              ),
                            ),
                          ],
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
                        'Aún no hay servicios registrados 📋',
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
                        onTap: () {
                          // si quieres que al tocar abra edición:
                          // Navigator.push(...);
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: isSmall ? 12 : 16,
                            vertical: isSmall ? 10 : 14,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Imagen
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
                              // Info
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      s.empresaOrganizacion,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: isSmall ? 15 : 16,
                                        fontWeight: FontWeight.bold,
                                        color: _primaryBlue,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    _itemDetalle(
                                      icon: Icons.work_outline_rounded,
                                      label: "Giro:",
                                      value: s.giro,
                                    ),
                                    _itemDetalle(
                                      icon: Icons.laptop_mac_rounded,
                                      label: "Modalidad:",
                                      value: s.modalidad ?? "No especificado",
                                    ),
                                    _itemDetalle(
                                      icon: Icons.phone_rounded,
                                      label: "Teléfono:",
                                      value: s.telefono ?? "No registrado",
                                    ),
                                    _itemDetalle(
                                      icon: Icons.email_outlined,
                                      label: "Correo:",
                                      value: s.correo ?? "No registrado",
                                    ),
                                    const SizedBox(height: 6),
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color:
                                          _primaryBlue.withOpacity(0.08),
                                          borderRadius:
                                          BorderRadius.circular(10),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.badge_outlined,
                                              size: 16,
                                              color: _primaryBlue,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              'ID: ${s.id ?? "-"}',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: _primaryBlue,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // menú
                              PopupMenuButton(
                                icon: const Icon(Icons.more_vert,
                                    color: Colors.black54),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                onSelected: (v) async {
                                  if (v == 'editar') {
                                    final edited = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            ServicioFormPage(servicio: s),
                                      ),
                                    );
                                    if (edited == true) _load();
                                  } else if (v == 'eliminar') {
                                    await _confirmDelete(s.id!);
                                  }
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'editar',
                                    child: Row(
                                      children: [
                                        Icon(Icons.edit,
                                            color: Color(0xFFFFA726)),
                                        SizedBox(width: 8),
                                        Text('Editar'),
                                      ],
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: 'eliminar',
                                    child: Row(
                                      children: [
                                        Icon(Icons.delete,
                                            color: Color(0xFFE53935)),
                                        SizedBox(width: 8),
                                        Text('Eliminar'),
                                      ],
                                    ),
                                  ),
                                ],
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
}

// ======================
// ⭐ WIDGETS REUTILIZABLES
// ======================

Widget _logoPlaceholder(double size) {
  return Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: const Color(0xFF007A9E).withOpacity(0.08),
      borderRadius: BorderRadius.circular(16),
    ),
    child: const Icon(
      Icons.business_center_rounded,
      size: 30,
      color: Color(0xFF007A9E),
    ),
  );
}

Widget _itemDetalle({
  required IconData icon,
  required String label,
  required String value,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: const Color(0xFF007A9E)),
        const SizedBox(width: 6),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
              ),
              children: [
                TextSpan(
                  text: "$label ",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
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
