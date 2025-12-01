import 'package:flutter/material.dart';
import '../models/inscripcion_regularizacion_model.dart';
import '../services/inscripcion_regularizacion_service.dart';
import 'inscripcion_regularizacion_form_page.dart';

class InscripcionRegularizacionListPage extends StatefulWidget {
  const InscripcionRegularizacionListPage({Key? key}) : super(key: key);

  @override
  State<InscripcionRegularizacionListPage> createState() =>
      _InscripcionRegularizacionListPageState();
}

class _InscripcionRegularizacionListPageState
    extends State<InscripcionRegularizacionListPage> {
  static const Color _primaryBlue = Color(0xFF007A9E);

  final service = InscripcionRegularizacionService();
  List<InscripcionRegularizacion> _inscripciones = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  // ========= Banner superior =========
  void _showTopMessage(String message, {bool success = true}) {
    final overlay = Overlay.of(context);
    if (overlay == null) return;

    final Color bg = success ? _primaryBlue : Colors.redAccent;

    final entry = OverlayEntry(
      builder: (ctx) => SafeArea(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
                    success ? Icons.check_circle_outline : Icons.error_outline,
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

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final list = await service.fetchAll();
      setState(() {
        _inscripciones = list;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      _showTopMessage('Error al cargar inscripciones: $e', success: false);
    }
  }

  Future<void> _confirmDelete(InscripcionRegularizacion insc) async {
    final res = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Eliminar inscripción',
            style: TextStyle(
              color: _primaryBlue,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            '¿Seguro que deseas eliminar la inscripción con código '
                '"${insc.codigoConfirmacion ?? 'Sin código'}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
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
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (res == true) {
      try {
        await service.delete(insc.id!);
        _showTopMessage('Inscripción eliminada correctamente');
        _load();
      } catch (e) {
        _showTopMessage('Error al eliminar inscripción: $e', success: false);
      }
    }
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
            const Icon(Icons.how_to_reg_rounded,
                color: _primaryBlue, size: 24),
            const SizedBox(width: 8),
            Text(
              'Inscripciones de regularización',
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
        child: _loading
            ? const Center(
          child: CircularProgressIndicator(color: _primaryBlue),
        )
            : _inscripciones.isEmpty
            ? const Center(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'Aún no hay inscripciones registradas.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _primaryBlue,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        )
            : ListView.builder(
          padding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          itemCount: _inscripciones.length,
          itemBuilder: (_, i) {
            final insc = _inscripciones[i];
            return _inscripcionTile(context, insc);
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final added = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const InscripcionRegularizacionFormPage(),
            ),
          );
          if (added == true) _load();
        },
        backgroundColor: _primaryBlue,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Nueva inscripción',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _inscripcionTile(
      BuildContext context, InscripcionRegularizacion insc) {
    final width = MediaQuery.of(context).size.width;
    final isSmall = width < 360;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _primaryBlue.withOpacity(0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(
          horizontal: isSmall ? 12 : 16,
          vertical: isSmall ? 6 : 8,
        ),
        leading: Container(
          width: isSmall ? 34 : 38,
          height: isSmall ? 34 : 38,
          decoration: BoxDecoration(
            color: _primaryBlue.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.qr_code_2_rounded,
            color: _primaryBlue,
            size: isSmall ? 20 : 22,
          ),
        ),
        title: Text(
          insc.codigoConfirmacion ?? 'Sin código',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: _primaryBlue,
            fontWeight: FontWeight.bold,
            fontSize: isSmall ? 14 : 15,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            'Asistió: ${insc.asistio ? "Sí" : "No"}',
            style: TextStyle(
              fontSize: isSmall ? 12 : 13,
              color: Colors.grey.shade700,
            ),
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: _primaryBlue),
              onPressed: () async {
                final updated = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        InscripcionRegularizacionFormPage(inscripcion: insc),
                  ),
                );
                if (updated == true) _load();
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.redAccent),
              onPressed: () => _confirmDelete(insc),
            ),
          ],
        ),
      ),
    );
  }
}
