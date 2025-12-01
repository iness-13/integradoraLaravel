// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'models/user_model.dart';
import 'services/auth_service.dart';
import 'pages/login.dart';
import 'pages/register.dart';
import 'pages/admin_home.dart';
import 'pages/profesor_home.dart';
import 'pages/alumno_home.dart';
import 'pages/estadias_home.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  // We'll try to auto-redirect if token + user exist
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UniServices',
      theme: ThemeData(primarySwatch: Colors.blue),
      routes: {
        '/': (context) => const SplashDecider(),
        LoginPage.routeName: (context) => const LoginPage(),
        RegisterPage.routeName: (context) => const RegisterPage(),
        '/adminHome': (context) => const AdminHome(),
        '/profesorHome': (context) => const ProfesorHome(),
        '/alumnoHome': (context) => const AlumnoHome(),
        '/estadiasHome': (context) => const EstadiasHome(),
      },
      initialRoute: '/',
    );
  }
}

class SplashDecider extends StatefulWidget {
  const SplashDecider({Key? key}) : super(key: key);

  @override
  State<SplashDecider> createState() => _SplashDeciderState();
}

class _SplashDeciderState extends State<SplashDecider> {
  final AuthService _auth = AuthService();

  @override
  void initState() {
    super.initState();
    _decide();
  }

  Future<void> _decide() async {
    final token = await _auth.getToken();
    final user = await _auth.getUserFromStorage();

    await Future.delayed(const Duration(milliseconds: 500));
    if (token != null && user != null) {
      final rol = user.rol;
      if (rol == 'admin') {
        Navigator.pushReplacementNamed(context, '/adminHome');
      } else if (rol == 'profesor') {
        Navigator.pushReplacementNamed(context, '/profesorHome');
      } else if (rol == 'alumno') {
        Navigator.pushReplacementNamed(context, '/alumnoHome');
      } else if (rol == 'admi_estadias') {
        Navigator.pushReplacementNamed(context, '/estadiasHome');
      } else {
        Navigator.pushReplacementNamed(context, LoginPage.routeName);
      }
    } else {
      Navigator.pushReplacementNamed(context, LoginPage.routeName);
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
