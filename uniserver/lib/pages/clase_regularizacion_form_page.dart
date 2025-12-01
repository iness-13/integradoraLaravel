// lib/pages/clase_regularizacion_form_page.dart
import 'package:flutter/material.dart';

import '../models/clase_regularizacion_model.dart';
import '../models/user_model.dart';
import '../services/clase_regularizacion_service.dart';
import '../services/user_service.dart';

class ClaseRegularizacionFormPage extends StatefulWidget {
  final ClaseRegularizacion? clase;
  const ClaseRegularizacionFormPage({Key? key, this.clase}) : super(key: key);

  @override
  State<ClaseRegularizacionFormPage> createState() =>
      _ClaseRegularizacionFormPageState();
}

class _ClaseRegularizacionFormPageState
    extends State<ClaseRegularizacionFormPage> {
  final _formKey = GlobalKey<FormState>();
  final service = ClaseRegularizacionService();
  final _userService = UserService();

  final TextEditingController _nombreC = TextEditingController();
  final TextEditingController _descripcionC = TextEditingController();
  final TextEditingController _cupoC = TextEditingController();
  final TextEditingController _horarioC = TextEditingController();

  static const Color _primaryBlue = Color(0xFF007A9E);

  // Lugares permitidos (mismos que en el backend)
  static const List<String> _lugares = [
    'CB-01',
    'CB-02',
    'CB-03',
    'CB-04',
    'CB-05',
    'CB-06',
    'CB-07',
    'CB-08',
    'CB-09',
    'CA-01',
    'CA-02',
    'CA-03',
    'CA-04',
    'CA-05',
    'CA-06',
    'CA-07',
    'CA-08',
    'CA-09',
    'CA-SJ',
  ];

  String? _selectedLugar;
  bool _activo = true;
  bool _saving = false;

  // lista de profesores
  List<UserModel> _profesores = [];
  bool _cargandoProfesores = true;
  int? _selectedProfesorId;

  @override
  void initState() {
    super.initState();

    // Si viene en modo edición, llenamos los campos
    if (widget.clase != null) {
      _nombreC.text = widget.clase!.nombreClase;
      _descripcionC.text = widget.clase!.descripcionC ?? '';
      _cupoC.text = widget.clase!.cupo.toString();
      _horarioC.text = widget.clase!.horario;
      _selectedLugar = widget.clase!.lugar;
      _activo = widget.clase!.activo;
      _selectedProfesorId = widget.clase!.profesorId;
    }

    _cargarProfesores();
  }

  Future<void> _cargarProfesores() async {
    try {
      final usuarios = await _userService.getUsuarios();
      final soloProfes = usuarios.where((u) => u.rol == 'profesor').toList();
      if (!mounted) return;
      setState(() {
        _profesores = soloProfes;
        _cargandoProfesores = false;

        if (_selectedProfesorId != null &&
            !_profesores.any((p) => p.id == _selectedProfesorId)) {
          _selectedProfesorId = null;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _cargandoProfesores = false);
      _showTopMessage('Error al cargar profesores: $e', error: true);
    }
  }

  @override
  void dispose() {
    _nombreC.dispose();
    _descripcionC.dispose();
    _cupoC.dispose();
    _horarioC.dispose();
    super.dispose();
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

  Future<void> _pickTime() async {
    TimeOfDay initialTime = TimeOfDay.now();

    if (_horarioC.text.isNotEmpty) {
      try {
        final parts = _horarioC.text.split(':');
        if (parts.length == 2) {
          final hour = int.parse(parts[0]);
          final minute = int.parse(parts[1]);
          initialTime = TimeOfDay(hour: hour, minute: minute);
        }
      } catch (_) {
        // si falla el parseo, usamos la hora actual
      }
    }

    final picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
      helpText: 'Selecciona el horario',
    );

    if (picked != null) {
      final String formatted =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      setState(() {
        _horarioC.text = formatted;
      });
    }
  }

  // ============================
  //   CONFIRMAR GUARDAR
  // ============================
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final isEdit = widget.clase != null;

    final res = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text(
            isEdit ? 'Actualizar clase' : 'Crear clase',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: _primaryBlue,
            ),
          ),
          content: Text(
            isEdit
                ? '¿Estás seguro de que deseas actualizar esta clase?'
                : '¿Estás seguro de que deseas crear esta nueva clase?',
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
                backgroundColor: _primaryBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Confirmar'),
            ),
          ],
        );
      },
    );

    if (res == true) {
      await _doSave();
    }
  }

  // ============================
  //   LÓGICA REAL DE GUARDAR
  // ============================
  Future<void> _doSave() async {
    setState(() => _saving = true);

    final int? cupoParsed = int.tryParse(_cupoC.text.trim());

    final clase = ClaseRegularizacion(
      claseId: widget.clase?.claseId,
      nombreClase: _nombreC.text.trim(),
      descripcionC: _descripcionC.text.trim().isEmpty
          ? null
          : _descripcionC.text.trim(),
      cupo: cupoParsed ?? 20,
      horario: _horarioC.text.trim(),
      lugar: _selectedLugar,
      activo: _activo,
      profesorId: _selectedProfesorId,
    );

    final isEdit = widget.clase != null;
    bool ok = false;

    try {
      if (!isEdit) {
        ok = await service.create(clase);
        if (ok) {
          _showTopMessage('Clase creada correctamente');
        }
      } else {
        ok = await service.update(widget.clase!.claseId!, clase);
        if (ok) {
          _showTopMessage('Clase actualizada correctamente');
        }
      }

      if (ok && mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      _showTopMessage('Error al guardar la clase: $e', error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.clase != null;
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
              isEdit ? 'Editar clase' : 'Crear clase',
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
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isSmall ? 14 : 20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Card(
                elevation: 5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(
                    color: _primaryBlue.withOpacity(0.2),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isSmall ? 16 : 20,
                    vertical: isSmall ? 18 : 24,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        Text(
                          'Datos de la clase de regularización',
                          style: TextStyle(
                            fontSize: isSmall ? 16 : 18,
                            fontWeight: FontWeight.bold,
                            color: _primaryBlue,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          isEdit
                              ? 'Actualiza la información de la clase'
                              : 'Completa el formulario para crear una nueva clase',
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontSize: isSmall ? 12 : 13,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 18),

                        // ===== NOMBRE =====
                        TextFormField(
                          controller: _nombreC,
                          decoration: const InputDecoration(
                            labelText: 'Nombre de la clase',
                            prefixIcon:
                            Icon(Icons.title, color: _primaryBlue),
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) =>
                          (v == null || v.trim().isEmpty)
                              ? 'Ingresa un nombre'
                              : null,
                        ),
                        const SizedBox(height: 14),

                        // ===== DESCRIPCIÓN =====
                        TextFormField(
                          controller: _descripcionC,
                          decoration: const InputDecoration(
                            labelText: 'Descripción (opcional)',
                            alignLabelWithHint: true,
                            prefixIcon: Icon(Icons.description_outlined,
                                color: _primaryBlue),
                            border: OutlineInputBorder(),
                          ),
                          maxLines: 3,
                        ),
                        const SizedBox(height: 14),

                        // ===== CUPO =====
                        TextFormField(
                          controller: _cupoC,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Cupo',
                            prefixIcon: Icon(Icons.people_alt_outlined,
                                color: _primaryBlue),
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Ingresa el cupo';
                            }
                            final n = int.tryParse(v.trim());
                            if (n == null) return 'Ingresa sólo números';
                            if (n <= 0) {
                              return 'El cupo debe ser mayor a 0';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),

                        // ===== HORARIO =====
                        TextFormField(
                          controller: _horarioC,
                          readOnly: true,
                          onTap: _pickTime,
                          decoration: const InputDecoration(
                            labelText: 'Horario (HH:mm)',
                            prefixIcon: Icon(Icons.access_time_rounded,
                                color: _primaryBlue),
                            border: OutlineInputBorder(),
                            hintText: 'Ejemplo: 14:30',
                          ),
                          validator: (v) =>
                          (v == null || v.trim().isEmpty)
                              ? 'Selecciona un horario'
                              : null,
                        ),
                        const SizedBox(height: 14),

                        // ===== LUGAR =====
                        DropdownButtonFormField<String>(
                          value: _selectedLugar,
                          items: _lugares
                              .map(
                                (lugar) => DropdownMenuItem<String>(
                              value: lugar,
                              child: Text(lugar),
                            ),
                          )
                              .toList(),
                          decoration: const InputDecoration(
                            labelText: 'Lugar',
                            prefixIcon: Icon(Icons.location_on_outlined,
                                color: _primaryBlue),
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (value) {
                            setState(() {
                              _selectedLugar = value;
                            });
                          },
                          validator: (v) =>
                          v == null ? 'Selecciona un lugar' : null,
                        ),
                        const SizedBox(height: 14),

                        // ===== PROFESOR =====
                        _cargandoProfesores
                            ? Row(
                          children: const [
                            SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: _primaryBlue,
                              ),
                            ),
                            SizedBox(width: 10),
                            Text('Cargando profesores...'),
                          ],
                        )
                            : DropdownButtonFormField<int>(
                          value: _selectedProfesorId,
                          decoration: const InputDecoration(
                            labelText: 'Profesor asignado',
                            prefixIcon: Icon(
                              Icons.person_outline,
                              color: _primaryBlue,
                            ),
                            border: OutlineInputBorder(),
                          ),
                          items: _profesores
                              .map(
                                (p) => DropdownMenuItem<int>(
                              value: p.id,
                              child: Text(
                                '${p.name} (${p.email})',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                              .toList(),
                          onChanged: (val) {
                            setState(() {
                              _selectedProfesorId = val;
                            });
                          },
                          validator: (v) => v == null
                              ? 'Selecciona un profesor'
                              : null,
                        ),
                        const SizedBox(height: 10),

                        // ===== ACTIVO =====
                        SwitchListTile(
                          value: _activo,
                          title: const Text(
                            'Activo',
                            style: TextStyle(
                              color: _primaryBlue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            'Controla si la clase está disponible para los alumnos',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                          ),
                          onChanged: (v) => setState(() => _activo = v),
                          activeColor: _primaryBlue,
                        ),
                        const SizedBox(height: 18),

                        // ===== BOTÓN GUARDAR =====
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _saving ? null : _save,
                            icon: _saving
                                ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                                : Icon(
                              isEdit
                                  ? Icons.save_alt
                                  : Icons.add_rounded,
                              color: Colors.white,
                            ),
                            label: Text(
                              _saving
                                  ? 'Guardando...'
                                  : (isEdit
                                  ? 'Actualizar clase'
                                  : 'Crear clase'),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryBlue,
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
              ),
            ),
          ),
        ),
      ),
    );
  }
}
