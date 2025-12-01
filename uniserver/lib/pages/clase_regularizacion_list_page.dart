// lib/pages/clase_regularizacion_list_page.dart
import 'package:flutter/material.dart';
import '../models/clase_regularizacion_model.dart';
import '../services/clase_regularizacion_service.dart';
import 'clase_regularizacion_form_page.dart';

class ClaseRegularizacionListPage extends StatefulWidget {
  const ClaseRegularizacionListPage({Key? key}) : super(key: key);

  @override
  State<ClaseRegularizacionListPage> createState() =>
      _ClaseRegularizacionListPageState();
}

class _ClaseRegularizacionListPageState
    extends State<ClaseRegularizacionListPage> {
  final ClaseRegularizacionService service = ClaseRegularizacionService();
  late Future<List<ClaseRegularizacion>> _future;

  static const Color _primaryBlue = Color(0xFF007A9E);

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = service.fetchAll();
  }

  Future<void> _refresh() async {
    setState(_load);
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

  Future<void> _openForm({ClaseRegularizacion? clase}) async {
    final changed = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ClaseRegularizacionFormPage(clase: clase),
      ),
    );
    if (changed == true) {
      _refresh();
    }
  }

  void _confirmDelete(ClaseRegularizacion c) {
    showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Eliminar clase',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: _primaryBlue,
            ),
          ),
          content: Text(
            '¿Estás seguro que deseas eliminar la clase "${c.nombreClase}" (ID ${c.claseId})?\n\n'
                'Esta acción no se puede deshacer.',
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
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    ).then((confirmed) async {
      if (confirmed != true) return;

      final ok = await service.delete(c.claseId!);
      if (!mounted) return;

      if (ok) {
        _showTopMessage('Clase eliminada correctamente');
        _refresh();
      } else {
        _showTopMessage('Error al eliminar la clase', error: true);
      }
    });
  }

  Widget _tile(BuildContext context, ClaseRegularizacion c) {
    final bool activa = c.activo;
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
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _openForm(clase: c),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isSmall ? 12 : 16,
            vertical: isSmall ? 10 : 14,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Ícono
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

              // Información principal
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nombre + menú
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            c.nombreClase,
                            style: TextStyle(
                              fontSize: isSmall ? 15 : 16,
                              fontWeight: FontWeight.bold,
                              color: _primaryBlue,
                            ),
                          ),
                        ),
                        PopupMenuButton<String>(
                          onSelected: (v) {
                            if (v == 'edit') _openForm(clase: c);
                            if (v == 'delete') _confirmDelete(c);
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: 'edit',
                              child: Text('Editar'),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('Eliminar'),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),

                    if ((c.descripcionC ?? '').isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(
                          c.descripcionC!,
                          style: TextStyle(
                            fontSize: isSmall ? 12 : 13,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ),

                    // Chips de info (horario, lugar, cupo)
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
                          label: 'Cupo: ${c.cupo}',
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    // Estado
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: activa
                              ? Colors.green.withOpacity(0.12)
                              : Colors.grey.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              activa
                                  ? Icons.check_circle_outline
                                  : Icons.pause_circle_outline,
                              size: 16,
                              color: activa ? Colors.green : Colors.grey,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              activa ? 'Activa' : 'Inactiva',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: activa ? Colors.green : Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
            const Icon(Icons.class_outlined, color: _primaryBlue, size: 24),
            const SizedBox(width: 8),
            Text(
              'Clases de Regularización',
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
          child: FutureBuilder<List<ClaseRegularizacion>>(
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
                        'Error al cargar las clases',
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
                        'No hay clases registradas aún',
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: _primaryBlue,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Nueva clase',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
