import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);
  static const routeName = '/login';

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  final AuthService _auth = AuthService();
  final _formKey = GlobalKey<FormState>();
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController passCtrl = TextEditingController();
  bool loading = false;

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller =
    AnimationController(vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
    _fadeAnimation =
        Tween<double>(begin: 0.7, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color azulPrincipal = Color(0xFF006B8F);
    const Color verdeAcento = Color(0xFF4BC87C);
    const Color naranjaDetalle = Color(0xFFF7A325);
    const Color fondoClaro = Color(0xFFF9FAFB);

    return Scaffold(
      backgroundColor: fondoClaro,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE8F9FB), Color(0xFFF6FFF9)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28.0),
            child: AnimatedBuilder(
              animation: _fadeAnimation,
              builder: (context, _) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // 🔹 Logo UniServices
                    Icon(
                      Icons.school_rounded,
                      color: azulPrincipal.withOpacity(_fadeAnimation.value),
                      size: 85,
                    ),
                    const SizedBox(height: 12),

                    Text(
                      'UniServices',
                      style: TextStyle(
                        color: azulPrincipal.withOpacity(_fadeAnimation.value),
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Conecta conocimiento y servicios universitarios',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 35),

                    // 🧩 Formulario de login
                    Form(
                      key: _formKey,
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12.withOpacity(0.08),
                              blurRadius: 15,
                              offset: const Offset(0, 6),
                            )
                          ],
                        ),
                        child: Column(
                          children: [
                            _buildTextField(
                              controller: emailCtrl,
                              label: "Correo institucional",
                              icon: Icons.email_outlined,
                              color: azulPrincipal,
                              validator: (v) =>
                              (v == null || !v.contains('@'))
                                  ? 'Correo inválido'
                                  : null,
                            ),
                            const SizedBox(height: 18),
                            _buildTextField(
                              controller: passCtrl,
                              label: "Contraseña",
                              icon: Icons.lock_outline,
                              obscure: true,
                              color: verdeAcento,
                              validator: (v) => (v == null || v.isEmpty)
                                  ? 'Ingresa contraseña'
                                  : null,
                            ),
                            const SizedBox(height: 30),

                            // 🟩 Botón de inicio de sesión
                            ElevatedButton(
                              onPressed: loading ? null : _onLogin,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: azulPrincipal,
                                minimumSize: const Size(double.infinity, 50),
                                elevation: 4,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: loading
                                  ? const CircularProgressIndicator(
                                  color: Colors.white)
                                  : const Text(
                                "Iniciar sesión",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // 🔹 Enlace de registro
                    TextButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, '/register'),
                      child: Text(
                        '¿No tienes cuenta? Regístrate aquí',
                        style: TextStyle(
                          color: naranjaDetalle,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                );
              },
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
    required Color color,
    bool obscure = false,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      validator: validator,
      style: const TextStyle(color: Colors.black87),
      cursorColor: color,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: color),
        labelText: label,
        labelStyle: TextStyle(color: color.withOpacity(0.9)),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color, width: 1.8),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color.withOpacity(0.4), width: 1.2),
        ),
      ),
    );
  }

  Future<void> _onLogin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => loading = true);

    final res =
    await _auth.login(email: emailCtrl.text.trim(), password: passCtrl.text);
    setState(() => loading = false);

    if (res['ok'] == true) {
      final UserModel? user = await _auth.getUserFromStorage();
      final rol = user?.rol ?? (res['data']?['rol'] ?? 'alumno');

      if (rol == 'admin') {
        Navigator.pushReplacementNamed(context, '/adminHome');
      } else if (rol == 'profesor') {
        Navigator.pushReplacementNamed(context, '/profesorHome');
      } else if (rol == 'alumno') {
        Navigator.pushReplacementNamed(context, '/alumnoHome');
      } else if (rol == 'admi_estadias') {
        Navigator.pushReplacementNamed(context, '/estadiasHome');
      } else {
        Navigator.pushReplacementNamed(context, '/alumnoHome');
      }
    } else {
      final msg = res['message'] ?? 'Error en login';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(msg)));
    }
  }
}
