// lib/services/auth_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user_model.dart';
import '../config.dart'; // ← IMPORTANTE: trae la URL global

class AuthService {
  // Ya NO usamos 127.0.0.1
  // Ahora todo apunta al archivo config.dart
  static final String baseUrl = AppConfig.baseUrl;

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  // Keys for secure storage
  final String _tokenKey = 'auth_token';
  final String _userKey = 'auth_user';

  // --------------------------------------------------------------------------
  // REGISTER
  // --------------------------------------------------------------------------
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String rol, // 'profesor' o 'alumno'
  }) async {
    final uri = Uri.parse('$baseUrl/register');

    final resp = await http.post(uri, body: {
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': passwordConfirmation,
      'rol': rol,
    });

    final body = jsonDecode(resp.body);

    if (resp.statusCode == 201 || resp.statusCode == 200) {
      final data = body['data'] ?? body;

      final token = data['token'] ?? '';
      final userJson = data['user'] ?? {};

      if (token.isNotEmpty) {
        await _secureStorage.write(key: _tokenKey, value: token);
        await _secureStorage.write(key: _userKey, value: jsonEncode(userJson));
      }

      return {'ok': true, 'data': data};
    }

    return {
      'ok': false,
      'message': body['message'] ?? 'Error en registro',
      'errors': body,
    };
  }

  // --------------------------------------------------------------------------
  // LOGIN
  // --------------------------------------------------------------------------
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final uri = Uri.parse('$baseUrl/login');

    final resp = await http.post(uri, body: {
      'email': email,
      'password': password,
    });

    final body = jsonDecode(resp.body);

    if (resp.statusCode == 200) {
      final data = body['data'] ?? body;

      final token = data['token'] ?? '';
      final userJson = data['user'] ?? {};

      if (token.isNotEmpty) {
        await _secureStorage.write(key: _tokenKey, value: token);
        await _secureStorage.write(key: _userKey, value: jsonEncode(userJson));
      }

      return {'ok': true, 'data': data};
    }

    return {
      'ok': false,
      'message': body['message'] ?? 'Credenciales inválidas',
      'errors': body,
    };
  }

  // --------------------------------------------------------------------------
  // LOGOUT
  // --------------------------------------------------------------------------
  Future<void> logout() async {
    await _secureStorage.delete(key: _tokenKey);
    await _secureStorage.delete(key: _userKey);
  }

  // --------------------------------------------------------------------------
  // OBTENER TOKEN
  // --------------------------------------------------------------------------
  Future<String?> getToken() async {
    return await _secureStorage.read(key: _tokenKey);
  }

  // --------------------------------------------------------------------------
  // OBTENER USUARIO GUARDADO
  // --------------------------------------------------------------------------
  Future<UserModel?> getUserFromStorage() async {
    final s = await _secureStorage.read(key: _userKey);
    if (s == null) return null;

    final json = jsonDecode(s);
    return UserModel.fromJson(json);
  }

  // --------------------------------------------------------------------------
  // HEADERS CON TOKEN
  // --------------------------------------------------------------------------
  Future<Map<String, String>> getAuthHeaders() async {
    final token = await getToken();

    if (token == null) {
      return {'Content-Type': 'application/json'};
    }

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }
}
