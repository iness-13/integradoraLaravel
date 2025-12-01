import 'package:flutter/material.dart';
import '../models/inscripcion_regularizacion_model.dart';
import '../services/inscripcion_regularizacion_service.dart';

class InscripcionRegularizacionFormPage extends StatefulWidget {
  final InscripcionRegularizacion? inscripcion;
  const InscripcionRegularizacionFormPage({Key? key, this.inscripcion})
      : super(key: key);

  @override
  State<InscripcionRegularizacionFormPage> createState() =>
      _InscripcionRegularizacionFormPageState();
}

class _InscripcionRegularizacionFormPageState
    extends State<InscripcionRegularizacionFormPage> {
  static const Color _primaryBlue = Color(0xFF007A9E);

  final _formKey = GlobalKey<FormState>();
  final _codigoCtrl = TextEditingController();
  bool _asistio = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.inscripcion != null) {
      _codigoCtrl.text = widget.inscripcion!.codigoConfirmacion ?? '';
      _asistio = widget.inscripcion!.asistio;
    }
  }

  @override
  void dispose() {
    _codigoCtrl.dispose();
    super.dispose();
  }

  // ========= Banner superior estilo app =========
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
            child: AnimatedSlide(
              duration: const Duration(milliseconds: 250),
              offset: const Offset(0, 0),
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
      ),
    );

    overlay.insert(entry);
    Future.delayed(const Duration(seconds: 2), () {
      entry.remove();
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final service = InscripcionRegularizacionService();

    final insc = InscripcionRegularizacion(
      asistio: _asistio,
      codigoConfirmacion: _codigoCtrl.text.trim(),
      fechaInscripcion: widget.inscripcion?.fechaInscripcion ?? DateTime.now(),
    );

    bool ok = false;
    final bool isEdit = widget.inscripcion != null;

    try {
      if (isEdit) {
        ok = await service.update(widget.inscripcion!.id!, insc);
      } else {
        ok = await service.create(insc);
      }

      if (!mounted) return;

      if (ok) {
        _showTopMessage(
          isEdit
              ? 'Inscripción actualizada correctamente'
              : 'Inscripción creada correctamente',
          success: true,
        );
        Navigator.pop(context, true);
      } else {
        _showTopMessage('No se pudo guardar la inscripción', success: false);
      }
    } catch (e) {
      if (!mounted) return;
      _showTopMessage('Error al guardar: $e', success: false);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isEdit = widget.inscripcion != null;

    final width = MediaQuery.of(context).size.width;
    final bool isSmall = width < 360;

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
            const Icon(Icons.how_to_reg_rounded, color: _primaryBlue, size: 24),
            const SizedBox(width: 8),
            Text(
              isEdit ? 'Editar inscripción' : 'Nueva inscripción',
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
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE8F8F5), Color(0xFFECF9FA)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isSmall ? 16 : 20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 550),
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
                    vertical: isSmall ? 18 : 22,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Datos de la inscripción',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: isSmall ? 16 : 18,
                            fontWeight: FontWeight.bold,
                            color: _primaryBlue,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          isEdit
                              ? 'Actualiza el estado de asistencia y el código de confirmación.'
                              : 'Registra una nueva inscripción para la clase de regularización.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontSize: isSmall ? 12 : 13,
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Código
                        TextFormField(
                          controller: _codigoCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Código de confirmación',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(
                              Icons.confirmation_number_outlined,
                              color: _primaryBlue,
                            ),
                          ),
                          validator: (v) => v == null || v.trim().isEmpty
                              ? 'Ingresa el código de confirmación'
                              : null,
                        ),
                        const SizedBox(height: 14),

                        // Asistió
                        SwitchListTile(
                          value: _asistio,
                          onChanged: (v) => setState(() => _asistio = v),
                          activeColor: _primaryBlue,
                          title: const Text(
                            'Asistió a la clase',
                            style: TextStyle(
                              color: _primaryBlue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            'Marca si el alumno asistió a la clase de regularización.',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _saving ? null : _save,
                            icon: _saving
                                ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                                : const Icon(
                              Icons.save_rounded,
                              color: Colors.white,
                            ),
                            label: Text(
                              _saving
                                  ? 'Guardando...'
                                  : (isEdit ? 'Actualizar inscripción' : 'Guardar inscripción'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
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
