import 'package:flutter/material.dart';
import '../models/materia_model.dart';
import '../services/materia_service.dart';

class MateriasCrudPage extends StatefulWidget {
  const MateriasCrudPage({Key? key}) : super(key: key);

  @override
  State<MateriasCrudPage> createState() => _MateriasCrudPageState();
}

class _MateriasCrudPageState extends State<MateriasCrudPage> {
  final MateriaService _service = MateriaService();
  List<Materia> _materias = [];
  bool _loading = true;

  static const Color primaryBlue = Color(0xFF007A9E);

  @override
  void initState() {
    super.initState();
    _loadMaterias();
  }

  // ========= Banner superior estilo app =========
  void _showTopMessage(String message, {bool success = true}) {
    final overlay = Overlay.of(context);
    if (overlay == null) return;

    final bg = success ? primaryBlue : Colors.redAccent;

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

  Future<void> _loadMaterias() async {
    try {
      final materias = await _service.getMaterias();
      if (!mounted) return;
      setState(() {
        _materias = materias;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      _showTopMessage('Error al cargar materias: $e', success: false);
    }
  }

  // ---------- FORMULARIO BONITO + RESPONSIVE ----------
  void _openForm({Materia? materia}) {
    final nombreCtrl = TextEditingController(text: materia?.nombreM ?? '');
    final descCtrl = TextEditingController(text: materia?.descripcionM ?? '');

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        final width = MediaQuery.of(context).size.width;
        final isSmall = width < 360;

        return Dialog(
          backgroundColor: Colors.white,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: Padding(
            padding: EdgeInsets.all(isSmall ? 16 : 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.menu_book_rounded,
                      size: 48, color: primaryBlue),
                  const SizedBox(height: 10),
                  Text(
                    materia == null ? "Agregar materia" : "Editar materia",
                    style: TextStyle(
                      fontSize: isSmall ? 18 : 20,
                      fontWeight: FontWeight.bold,
                      color: primaryBlue,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 18),

                  // Nombre
                  TextField(
                    controller: nombreCtrl,
                    decoration: InputDecoration(
                      labelText: 'Nombre de la materia',
                      prefixIcon:
                      const Icon(Icons.title, color: primaryBlue),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Descripción
                  TextField(
                    controller: descCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Descripción',
                      alignLabelWithHint: true,
                      prefixIcon: const Icon(Icons.description_outlined,
                          color: primaryBlue),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text(
                          "Cancelar",
                          style: TextStyle(fontSize: 15),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          final nombre = nombreCtrl.text.trim();

                          if (nombre.isEmpty) {
                            _showTopMessage(
                              'El nombre de la materia es obligatorio',
                              success: false,
                            );
                            return;
                          }

                          final nueva = Materia(
                            nombreM: nombre,
                            descripcionM: descCtrl.text.trim().isEmpty
                                ? null
                                : descCtrl.text.trim(),
                          );

                          try {
                            if (materia == null) {
                              await _service.createMateria(nueva);
                              _showTopMessage(
                                  'Materia creada correctamente ✅');
                            } else {
                              await _service.updateMateria(
                                  materia.materiaId!, nueva);
                              _showTopMessage(
                                  'Materia actualizada correctamente ✅');
                            }

                            if (!mounted) return;
                            Navigator.pop(context);
                            _loadMaterias();
                          } catch (e) {
                            _showTopMessage(
                              'Error al guardar materia: $e',
                              success: false,
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryBlue,
                          padding: EdgeInsets.symmetric(
                            horizontal: isSmall ? 18 : 24,
                            vertical: isSmall ? 10 : 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          materia == null ? "Guardar" : "Actualizar",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    ],
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ---------- CONFIRMAR DELETE BONITO ----------
  Future<void> _confirmDelete(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text(
          'Eliminar materia',
          style: TextStyle(
            color: primaryBlue,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text(
          '¿Seguro que deseas eliminar esta materia? '
              'Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancelar',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _service.deleteMateria(id);
        _showTopMessage('Materia eliminada correctamente ✅');
        _loadMaterias();
      } catch (e) {
        _showTopMessage('Error al eliminar materia: $e', success: false);
      }
    }
  }

  // ---------- CARD BONITA + RESPONSIVE ----------
  Widget _materiaTile(Materia m) {
    final width = MediaQuery.of(context).size.width;
    final isSmall = width < 360;

    return Container(
      margin: EdgeInsets.symmetric(
        vertical: 8,
        horizontal: isSmall ? 10 : 16,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: primaryBlue.withOpacity(0.25)),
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
        onTap: () => _openForm(materia: m),
        leading: CircleAvatar(
          radius: isSmall ? 22 : 26,
          backgroundColor: primaryBlue.withOpacity(0.15),
          child: Icon(Icons.menu_book_rounded,
              color: primaryBlue, size: isSmall ? 22 : 26),
        ),
        title: Text(
          m.nombreM,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: primaryBlue,
            fontSize: isSmall ? 15 : 16,
          ),
        ),
        subtitle: Text(
          m.descripcionM ?? 'Sin descripción',
          style: TextStyle(
            color: Colors.grey.shade700,
            fontSize: isSmall ? 12 : 13,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: primaryBlue),
              onPressed: () => _openForm(materia: m),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.redAccent),
              onPressed: () => _confirmDelete(m.materiaId!),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- UI PRINCIPAL ----------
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
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.menu_book_rounded, color: primaryBlue),
            const SizedBox(width: 8),
            Text(
              'Gestión de materias',
              style: TextStyle(
                color: primaryBlue,
                fontWeight: FontWeight.bold,
                fontSize: isSmall ? 18 : 19,
                letterSpacing: 1.1,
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
            ? const Center(child: CircularProgressIndicator())
            : _materias.isEmpty
            ? const Center(
          child: Text(
            'No hay materias registradas',
            style: TextStyle(
              color: primaryBlue,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
        )
            : ListView.builder(
          itemCount: _materias.length,
          itemBuilder: (_, i) => _materiaTile(_materias[i]),
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: primaryBlue,
        onPressed: () => _openForm(),
        label: const Text(
          "Agregar",
          style: TextStyle(color: Colors.white),
        ),
        icon: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
