import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/clase_regularizacion_model.dart';
import '../config.dart'; // 👈 IMPORTANTE

class ClaseRegularizacionService {
  // 👇 Ahora la URL es global
  final String baseUrl = '${AppConfig.baseUrl}/clases_regularizacion';

  // 🔹 Obtener todas las clases
  Future<List<ClaseRegularizacion>> fetchAll() async {
    final res = await http.get(Uri.parse(baseUrl));

    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);

      final List<dynamic> list =
      body is List ? body : (body['data'] ?? []);

      return list
          .map((e) => ClaseRegularizacion.fromJson(e))
          .toList();
    } else {
      throw Exception('Error al obtener clases: ${res.statusCode}');
    }
  }

  // 🔹 Obtener una clase por ID
  Future<ClaseRegularizacion?> fetchById(int id) async {
    final res = await http.get(Uri.parse('$baseUrl/$id'));

    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);
      final Map<String, dynamic> obj =
      body is Map ? body : (body['data'] ?? {});

      return ClaseRegularizacion.fromJson(obj);
    } else {
      return null;
    }
  }

  // 🔹 Crear clase
  Future<bool> create(ClaseRegularizacion c) async {
    final res = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(c.toJson()),
    );

    if (res.statusCode == 201 || res.statusCode == 200) {
      return true;
    } else {
      print('Error al crear clase: ${res.statusCode} ${res.body}');
      return false;
    }
  }

  // 🔹 Actualizar clase
  Future<bool> update(int id, ClaseRegularizacion c) async {
    final res = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(c.toJson()),
    );

    return res.statusCode == 200;
  }

  // 🔹 Eliminar clase
  Future<bool> delete(int id) async {
    final res = await http.delete(Uri.parse('$baseUrl/$id'));
    return res.statusCode == 200;
  }
}
