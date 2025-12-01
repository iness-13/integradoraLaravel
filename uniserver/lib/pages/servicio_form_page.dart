import 'dart:io' show File;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uniserver/models/servicio_model.dart';
import 'package:uniserver/services/servicio_service.dart';

class ServicioFormPage extends StatefulWidget {
  final Servicio? servicio;

  const ServicioFormPage({Key? key, this.servicio}) : super(key: key);

  @override
  State<ServicioFormPage> createState() => _ServicioFormPageState();
}

class _ServicioFormPageState extends State<ServicioFormPage> {
  final _formKey = GlobalKey<FormState>();
  final ServicioService service = ServicioService();

  // Controllers
  final empresaCtrl = TextEditingController();
  final nombreComercialCtrl = TextEditingController();
  final giroCtrl = TextEditingController();
  final nombreContactoCtrl = TextEditingController();
  final telefonoCtrl = TextEditingController();
  final correoCtrl = TextEditingController();

  final domicilioCtrl = TextEditingController();
  final estadoCtrl = TextEditingController();
  final municipioCtrl = TextEditingController();
  final domicilioExtraCtrl = TextEditingController();

  final nivelAcademicoCtrl = TextEditingController();
  final perfilCtrl = TextEditingController();
  final horariosCtrl = TextEditingController();
  final conocimientosCtrl = TextEditingController();
  final descripcionCtrl = TextEditingController();
  final urlUbicacionCtrl = TextEditingController();

  final modalidadCtrl = TextEditingController();

  File? _imageFile;
  Uint8List? _imageBytes;
  XFile? _pickedFile;

  final picker = ImagePicker();
  bool loading = false;

  static const Color _primaryBlue = Color(0xFF007A9E);

  @override
  void initState() {
    super.initState();
    if (widget.servicio != null) {
      final s = widget.servicio!;
      empresaCtrl.text = s.empresaOrganizacion;
      nombreComercialCtrl.text = s.nombreComercial ?? '';
      giroCtrl.text = s.giro;
      nombreContactoCtrl.text = s.nombreContacto ?? '';
      telefonoCtrl.text = s.telefono ?? '';
      correoCtrl.text = s.correo ?? '';
      domicilioCtrl.text = s.domicilio ?? '';
      estadoCtrl.text = s.estado ?? '';
      municipioCtrl.text = s.municipioDelegacion ?? '';
      domicilioExtraCtrl.text = s.domicilioExtra ?? '';
      nivelAcademicoCtrl.text = s.nivelAcademico ?? '';
      perfilCtrl.text = s.perfilRequerido ?? '';
      horariosCtrl.text = s.horarios ?? '';
      conocimientosCtrl.text = s.conocimientosNecesarios ?? '';
      modalidadCtrl.text = s.modalidad ?? '';
      descripcionCtrl.text = s.descripcion ?? '';
      urlUbicacionCtrl.text = s.urlUbicacion ?? '';
    }
  }

  @override
  void dispose() {
    empresaCtrl.dispose();
    nombreComercialCtrl.dispose();
    giroCtrl.dispose();
    nombreContactoCtrl.dispose();
    telefonoCtrl.dispose();
    correoCtrl.dispose();
    domicilioCtrl.dispose();
    estadoCtrl.dispose();
    municipioCtrl.dispose();
    domicilioExtraCtrl.dispose();
    nivelAcademicoCtrl.dispose();
    perfilCtrl.dispose();
    horariosCtrl.dispose();
    conocimientosCtrl.dispose();
    descripcionCtrl.dispose();
    urlUbicacionCtrl.dispose();
    modalidadCtrl.dispose();
    super.dispose();
  }

  // ===========================
  //  NOTIFICACIÓN TIPO BANNER
  // ===========================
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

  Future<void> pickImage() async {
    final XFile? picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
    );
    if (picked == null) return;

    _pickedFile = picked;

    if (kIsWeb) {
      final bytes = await picked.readAsBytes();
      setState(() {
        _imageBytes = bytes;
        _imageFile = null;
      });
    } else {
      setState(() {
        _imageFile = File(picked.path);
        _imageBytes = null;
      });
    }
  }

  Future<void> submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => loading = true);

    final data = {
      'empresa_organizacion': empresaCtrl.text,
      'nombre_comercial': nombreComercialCtrl.text,
      'giro': giroCtrl.text,
      'nombre_contacto': nombreContactoCtrl.text,
      'telefono': telefonoCtrl.text,
      'correo': correoCtrl.text,
      'domicilio': domicilioCtrl.text,
      'estado': estadoCtrl.text,
      'municipio_delegacion': municipioCtrl.text,
      'domicilio_extra': domicilioExtraCtrl.text,
      'nivel_academico': nivelAcademicoCtrl.text,
      'perfil_requerido': perfilCtrl.text,
      'horarios': horariosCtrl.text,
      'conocimientos_necesarios': conocimientosCtrl.text,
      'modalidad': modalidadCtrl.text,
      'descripcion': descripcionCtrl.text,
      'url_ubicacion': urlUbicacionCtrl.text,
    };

    try {
      if (widget.servicio == null) {
        await service.createServicio(data, _pickedFile);
        _showTopMessage('Servicio creado correctamente');
      } else {
        await service.updateServicio(widget.servicio!.id!, data, _pickedFile);
        _showTopMessage('Servicio actualizado correctamente');
      }

      // damos un pequeño tiempo para que se vea el mensaje
      await Future.delayed(const Duration(milliseconds: 600));
      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      _showTopMessage('ERROR: $e', error: true);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  // ===== Helpers de estilo =====

  Widget _sectionTitle(String text, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 6),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: _primaryBlue.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: _primaryBlue),
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: _primaryBlue,
            ),
          ),
        ],
      ),
    );
  }

  // Campo de texto “bonito”
  Widget styledField(
      String label,
      TextEditingController ctrl, {
        bool required = false,
        int maxLines = 1,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextFormField(
        controller: ctrl,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.grey.shade700),
          filled: true,
          fillColor: Colors.white,
          prefixIconColor: _primaryBlue,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: _primaryBlue.withOpacity(0.18),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: _primaryBlue,
              width: 1.4,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: Colors.redAccent,
            ),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: Colors.redAccent,
            ),
          ),
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        ),
        validator: required
            ? (v) => v == null || v.trim().isEmpty ? "Campo requerido" : null
            : null,
      ),
    );
  }

  // Select “bonito”
  Widget styledSelect({
    required String label,
    required String? value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: DropdownButtonFormField<String>(
        value: (value != null && value.isNotEmpty) ? value : null,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.grey.shade700),
          filled: true,
          fillColor: Colors.white,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: _primaryBlue.withOpacity(0.18),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: _primaryBlue,
              width: 1.4,
            ),
          ),
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        ),
        icon: const Icon(Icons.expand_more),
        borderRadius: BorderRadius.circular(14),
        items: items
            .map(
              (e) => DropdownMenuItem(
            value: e,
            child: Text(e),
          ),
        )
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.servicio != null;
    final imageUrl = editing && widget.servicio!.imagen != null
        ? widget.servicio!.imagenUrl(ServicioService.baseStorageUrl)
        : null;

    final width = MediaQuery.of(context).size.width;
    final isSmall = width < 360;
    final cardPaddingH = isSmall ? 14.0 : 20.0;
    final cardPaddingV = isSmall ? 18.0 : 22.0;
    final imgHeight = isSmall ? 150.0 : 180.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F9FB),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: true,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.business_center_outlined,
                color: _primaryBlue, size: 24),
            const SizedBox(width: 8),
            Text(
              editing ? 'Editar servicio social' : 'Nuevo servicio social',
              style: TextStyle(
                color: _primaryBlue,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.1,
                fontSize: isSmall ? 17 : 18,
              ),
            ),
          ],
        ),
        iconTheme: const IconThemeData(color: _primaryBlue),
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
          padding: const EdgeInsets.all(18),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Card(
                elevation: 5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(
                    color: _primaryBlue.withOpacity(0.20),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: cardPaddingH,
                    vertical: cardPaddingV,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Text(
                            'Datos del servicio social',
                            style: TextStyle(
                              fontSize: isSmall ? 17 : 18,
                              fontWeight: FontWeight.bold,
                              color: _primaryBlue,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Center(
                          child: Text(
                            editing
                                ? 'Actualiza la información del servicio'
                                : 'Completa el formulario para registrar un nuevo servicio',
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontSize: 13,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),

                        // Sección: Empresa
                        _sectionTitle('Datos de la empresa', Icons.apartment),
                        styledField('Empresa / Organización', empresaCtrl,
                            required: true),
                        styledField('Nombre comercial', nombreComercialCtrl),
                        styledField('Giro', giroCtrl, required: true),

                        _sectionTitle('Contacto', Icons.person_outline),
                        styledField('Nombre de contacto', nombreContactoCtrl),
                        styledField('Teléfono', telefonoCtrl),
                        styledField('Correo electrónico', correoCtrl),

                        _sectionTitle('Ubicación', Icons.location_on_outlined),
                        styledField('Domicilio', domicilioCtrl),
                        styledField('Estado', estadoCtrl),
                        styledField('Municipio / Delegación', municipioCtrl),
                        styledField('Domicilio extra', domicilioExtraCtrl),
                        styledField(
                            'URL de ubicación (Google Maps)', urlUbicacionCtrl),

                        _sectionTitle(
                            'Perfil del alumno', Icons.school_outlined),
                        styledSelect(
                          label: 'Nivel académico',
                          value: nivelAcademicoCtrl.text,
                          items: const ['TSU', 'Ingeniería'],
                          onChanged: (val) =>
                          nivelAcademicoCtrl.text = val ?? '',
                        ),
                        styledField('Perfil requerido', perfilCtrl,
                            maxLines: 2),
                        styledField('Horarios', horariosCtrl),
                        styledField('Conocimientos necesarios',
                            conocimientosCtrl,
                            maxLines: 2),

                        styledSelect(
                          label: 'Modalidad',
                          value: modalidadCtrl.text,
                          items: const ['Presencial', 'Híbrida', 'Virtual'],
                          onChanged: (val) =>
                          modalidadCtrl.text = val ?? '',
                        ),

                        _sectionTitle(
                            'Detalles adicionales', Icons.info_outline),
                        styledField('Descripción del servicio', descripcionCtrl,
                            maxLines: 3),

                        _sectionTitle(
                            'Imagen del servicio', Icons.image_outlined),
                        const SizedBox(height: 4),

                        ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: Container(
                            height: imgHeight,
                            width: double.infinity,
                            color: Colors.grey[200],
                            child: _imageBytes != null
                                ? Image.memory(_imageBytes!,
                                fit: BoxFit.cover)
                                : _imageFile != null
                                ? Image.file(_imageFile!,
                                fit: BoxFit.cover)
                                : imageUrl != null
                                ? Image.network(
                              imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                              const Center(
                                child: Icon(
                                  Icons
                                      .broken_image_outlined,
                                  size: 40,
                                  color: Colors.grey,
                                ),
                              ),
                            )
                                : const Center(
                              child: Text(
                                'Sin imagen seleccionada',
                                style: TextStyle(
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: pickImage,
                            icon: const Icon(Icons.photo_library_outlined),
                            label: const Text('Seleccionar imagen'),
                            style: TextButton.styleFrom(
                              foregroundColor: _primaryBlue,
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Botón guardar
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: loading ? null : submit,
                            icon: loading
                                ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                                : const Icon(Icons.save_rounded,
                                color: Colors.white),
                            label: Text(
                              loading
                                  ? 'Guardando...'
                                  : (editing
                                  ? 'Actualizar servicio'
                                  : 'Guardar servicio'),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryBlue,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 14),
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
