import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';

class AdminCrudPage extends StatefulWidget {
  const AdminCrudPage({Key? key}) : super(key: key);

  @override
  State<AdminCrudPage> createState() => _AdminCrudPageState();
}

class _AdminCrudPageState extends State<AdminCrudPage> {
  final UserService _userService = UserService();
  late Future<List<UserModel>> _usersFuture;

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _selectedRol = 'alumno';
  int? _editingId;

  static const Color primaryBlue = Color(0xFF007A9E);

  @override
  void initState() {
    super.initState();
    _usersFuture = _userService.getUsuarios();
  }

  void _refreshUsers() {
    setState(() {
      _usersFuture = _userService.getUsuarios();
    });
  }

  // =============== FORMULARIO BONITO EN DIALOG ===============
  void _openForm({UserModel? user}) {
    if (user != null) {
      // Editar usuario
      _editingId = user.id;
      _nameController.text = user.name;
      _emailController.text = user.email;
      _selectedRol = user.rol ?? 'alumno';
      _passwordController.clear();
    } else {
      // Crear nuevo usuario
      _editingId = null;
      _nameController.clear();
      _emailController.clear();
      _passwordController.clear();
      _selectedRol = 'alumno';
    }

    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.people_alt_outlined,
                        color: primaryBlue, size: 42),
                    const SizedBox(height: 10),
                    Text(
                      _editingId == null
                          ? 'Agregar usuario'
                          : 'Editar usuario',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: primaryBlue,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Nombre
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'Nombre',
                        prefixIcon: const Icon(Icons.person_outline,
                            color: primaryBlue),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (value) =>
                      value == null || value.trim().isEmpty
                          ? 'Campo requerido'
                          : null,
                    ),
                    const SizedBox(height: 14),

                    // Correo
                    TextFormField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        labelText: 'Correo',
                        prefixIcon: const Icon(Icons.email_outlined,
                            color: primaryBlue),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Campo requerido';
                        }
                        if (!value.contains('@')) {
                          return 'Correo inválido';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    // Contraseña (solo obligatoria al crear)
                    if (_editingId == null)
                      TextFormField(
                        controller: _passwordController,
                        decoration: InputDecoration(
                          labelText: 'Contraseña',
                          prefixIcon: const Icon(Icons.lock_outline,
                              color: primaryBlue),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        obscureText: true,
                        validator: (value) =>
                        value == null || value.trim().isEmpty
                            ? 'Campo requerido'
                            : null,
                      )
                    else
                      TextFormField(
                        controller: _passwordController,
                        decoration: InputDecoration(
                          labelText: 'Nueva contraseña (opcional)',
                          prefixIcon: const Icon(Icons.lock_outline,
                              color: primaryBlue),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        obscureText: true,
                      ),
                    const SizedBox(height: 14),

                    // Rol
                    DropdownButtonFormField<String>(
                      value: _selectedRol,
                      items: const [
                        DropdownMenuItem(
                            value: 'admin',
                            child: Text('Administrador')),
                        DropdownMenuItem(
                            value: 'profesor',
                            child: Text('Profesor')),
                        DropdownMenuItem(
                            value: 'admi_estadias',
                            child: Text('Estadías')),
                        DropdownMenuItem(
                            value: 'alumno',
                            child: Text('Alumno')),
                      ],
                      onChanged: (val) {
                        setState(() {
                          _selectedRol = val!;
                        });
                      },
                      decoration: InputDecoration(
                        labelText: 'Rol',
                        prefixIcon: const Icon(Icons.badge_outlined,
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
                          child: const Text('Cancelar'),
                        ),
                        ElevatedButton(
                          onPressed: () async {
                            if (_formKey.currentState!.validate()) {
                              try {
                                if (_editingId == null) {
                                  // Crear nuevo usuario
                                  await _userService.createUsuario(
                                    UserModel(
                                      name: _nameController.text.trim(),
                                      email: _emailController.text.trim(),
                                      password:
                                      _passwordController.text.trim(),
                                      rol: _selectedRol,
                                    ),
                                  );
                                  if (mounted) {
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                            '✅ Usuario creado correctamente'),
                                        backgroundColor: Colors.green,
                                      ),
                                    );
                                  }
                                } else {
                                  // Editar usuario existente
                                  await _userService.updateUsuario(
                                    _editingId!,
                                    UserModel(
                                      id: _editingId,
                                      name: _nameController.text.trim(),
                                      email: _emailController.text.trim(),
                                      password: _passwordController
                                          .text
                                          .trim()
                                          .isNotEmpty
                                          ? _passwordController.text.trim()
                                          : null,
                                      rol: _selectedRol,
                                    ),
                                  );
                                  if (mounted) {
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                            '✅ Usuario actualizado correctamente'),
                                        backgroundColor: Colors.blue,
                                      ),
                                    );
                                  }
                                }

                                if (mounted) {
                                  Navigator.pop(context);
                                  _refreshUsers();
                                }
                              } catch (e) {
                                if (mounted) {
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                          '❌ Error al guardar usuario: $e'),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                }
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryBlue,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            _editingId == null ? 'Guardar' : 'Actualizar',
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
          ),
        ),
      ),
    );
  }

  // =============== CONFIRMAR DELETE ===============
  void _confirmDelete(int id) async {
    final confirm = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content:
        const Text('¿Seguro que deseas eliminar este usuario?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _userService.deleteUsuario(id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('🗑️ Usuario eliminado correctamente'),
              backgroundColor: Colors.red,
            ),
          );
          _refreshUsers();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('❌ Error al eliminar usuario: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  // =============== CARD BONITA DE USUARIO ===============
  Widget _userTile(UserModel user) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: primaryBlue.withValues(alpha: 0.25),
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
        onTap: () => _openForm(user: user),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: primaryBlue.withValues(alpha: 0.15),
          child: const Icon(
            Icons.person_outline,
            color: primaryBlue,
            size: 24,
          ),
        ),
        title: Text(
          user.name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: primaryBlue,
            fontSize: 16,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            '${user.email}\nRol: ${user.rol ?? 'sin rol'}',
            style: TextStyle(
              color: Colors.grey.shade700,
              fontSize: 13,
            ),
          ),
        ),
        isThreeLine: true,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: primaryBlue),
              onPressed: () => _openForm(user: user),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _confirmDelete(user.id!),
            ),
          ],
        ),
      ),
    );
  }

  // =============== UI PRINCIPAL ===============
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F9FB),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: true,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.people_alt_outlined, color: primaryBlue, size: 24),
            SizedBox(width: 8),
            Text(
              'Gestión de Usuarios',
              style: TextStyle(
                color: primaryBlue,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.1,
                fontSize: 19,
              ),
            ),
          ],
        ),
        iconTheme: const IconThemeData(color: primaryBlue),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE8F8F5), Color(0xFFECF9FA)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: FutureBuilder<List<UserModel>>(
          future: _usersFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return ListView(
                children: const [
                  SizedBox(height: 200),
                  Center(child: CircularProgressIndicator()),
                ],
              );
            } else if (snapshot.hasError) {
              return ListView(
                children: [
                  const SizedBox(height: 80),
                  Center(
                    child: Text(
                      'Error: ${/* ignore */ snapshot.error}',
                      style: TextStyle(
                        color: Colors.red.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              );
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return ListView(
                children: const [
                  SizedBox(height: 80),
                  Center(
                    child: Text(
                      'No hay usuarios registrados.',
                      style: TextStyle(
                        color: primaryBlue,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              );
            }

            final users = snapshot.data!;
            return ListView.builder(
              itemCount: users.length,
              itemBuilder: (context, index) => _userTile(users[index]),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: primaryBlue,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Nuevo usuario',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}