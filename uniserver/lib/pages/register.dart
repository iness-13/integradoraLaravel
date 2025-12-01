import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({Key? key}) : super(key: key);
  static const routeName = '/register';

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final AuthService _auth = AuthService();

  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController passCtrl = TextEditingController();
  final TextEditingController passConfCtrl = TextEditingController();
  String selectedRol = 'alumno';
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE8F8F5), Color(0xFFECF9FA)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.school, size: 80, color: Color(0xFF007A9E)),
                const SizedBox(height: 10),
                const Text(
                  'UniServices',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF007A9E),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Regístrate y conecta conocimiento universitario',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 30),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        _buildTextField(
                          controller: nameCtrl,
                          label: 'Nombre completo',
                          icon: Icons.person_outline,
                          validator: (v) =>
                          v!.isEmpty ? 'Ingresa tu nombre completo' : null,
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: emailCtrl,
                          label: 'Correo institucional',
                          icon: Icons.email_outlined,
                          validator: (v) => !v!.contains('@')
                              ? 'Correo electrónico inválido'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: passCtrl,
                          label: 'Contraseña',
                          icon: Icons.lock_outline,
                          obscure: true,
                          validator: (v) => v!.length < 6
                              ? 'Debe tener al menos 6 caracteres'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: passConfCtrl,
                          label: 'Confirmar contraseña',
                          icon: Icons.lock_person_outlined,
                          obscure: true,
                          validator: (v) =>
                          v != passCtrl.text ? 'Las contraseñas no coinciden' : null,
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: selectedRol,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.badge_outlined,
                                color: Color(0xFF007A9E)),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            contentPadding: const EdgeInsets.all(14),
                            labelText: 'Rol',
                          ),
                          items: const [
                            DropdownMenuItem(
                                value: 'profesor', child: Text('Profesor')),
                            DropdownMenuItem(
                                value: 'alumno', child: Text('Alumno')),
                          ],
                          onChanged: (v) =>
                              setState(() => selectedRol = v ?? 'alumno'),
                        ),
                        const SizedBox(height: 25),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: loading ? null : _onRegister,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF007A9E),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 4,
                            ),
                            child: loading
                                ? const CircularProgressIndicator(
                                color: Colors.white)
                                : const Text(
                              'Registrarse',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () =>
                      Navigator.pushReplacementNamed(context, '/login'),
                  child: const Text(
                    '¿Ya tienes cuenta? Inicia sesión aquí',
                    style: TextStyle(
                      color: Color(0xFFFF9800),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscure = false,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF007A9E)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF007A9E), width: 2),
        ),
        contentPadding: const EdgeInsets.all(14),
      ),
    );
  }

  Future<void> _onRegister() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => loading = true);

    final res = await _auth.register(
      name: nameCtrl.text.trim(),
      email: emailCtrl.text.trim(),
      password: passCtrl.text,
      passwordConfirmation: passConfCtrl.text,
      rol: selectedRol,
    );

    setState(() => loading = false);

    if (res['ok'] == true) {
      Navigator.pushReplacementNamed(context, '/login');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res['message'] ?? 'Error en el registro')),
      );
    }
  }
}
