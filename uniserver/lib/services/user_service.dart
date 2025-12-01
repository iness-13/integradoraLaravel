import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';   // 👈 IMPORTANTE
import '../models/user_model.dart';

class UserService {
  // 👇 Ahora toma tu URL global
  String get baseUrl => "${AppConfig.baseUrl}/usuarios";

  // 🔹 Obtener todos los usuarios
  Future<List<UserModel>> getUsuarios() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);

      final List<dynamic> data =
      body is List ? body : (body['data'] ?? body);

      return data.map((u) => UserModel.fromJson(u)).toList();
    } else {
      print('❌ Error al obtener usuarios: ${response.body}');
      throw Exception('Error al obtener usuarios');
    }
  }

  // 🔹 Crear usuario
  Future<UserModel> createUsuario(UserModel user) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': user.name,
        'email': user.email,
        'password': user.password,
        'rol': user.rol,
      }),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return UserModel.fromJson(body is Map ? body : (body['data'] ?? {}));
    } else {
      print('❌ Error al crear usuario: ${response.body}');
      throw Exception('Error al crear usuario');
    }
  }

  // 🔹 Actualizar usuario
  Future<UserModel> updateUsuario(int id, UserModel user) async {
    final Map<String, dynamic> requestBody = {
      'name': user.name,
      'email': user.email,
      'rol': user.rol,
    };

    if (user.password != null && user.password!.isNotEmpty) {
      requestBody['password'] = user.password;
    }

    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(requestBody),
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return UserModel.fromJson(body is Map ? body : (body['data'] ?? {}));
    } else {
      print('❌ Error al actualizar usuario: ${response.body}');
      throw Exception('Error al actualizar usuario');
    }
  }

  // 🔹 Eliminar usuario
  Future<void> deleteUsuario(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));

    if (response.statusCode != 200 && response.statusCode != 204) {
      print('❌ Error al eliminar usuario: ${response.body}');
      throw Exception('Error al eliminar usuario');
    }
  }
}
