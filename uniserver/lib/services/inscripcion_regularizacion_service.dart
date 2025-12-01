import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/inscripcion_regularizacion_model.dart';
import '../config.dart'; // 👈 IMPORTANTE

class InscripcionRegularizacionService {
  // 👉 Usando la URL GLOBAL
  final String baseUrl =
      '${AppConfig.baseUrl}/inscripciones_regularizacion';

  // 🔹 Obtener todas
  Future<List<InscripcionRegularizacion>> fetchAll() async {
    final res = await http.get(Uri.parse(baseUrl));

    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);
      final List list =
      body is List ? body : (body['data'] ?? []);

      return list
          .map((e) => InscripcionRegularizacion.fromJson(e))
          .toList();
    } else {
      throw Exception(
          'Error al obtener inscripciones: ${res.statusCode}');
    }
  }

  // 🔹 Crear inscripción
  Future<bool> create(InscripcionRegularizacion inscripcion) async {
    final res = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(inscripcion.toJson()),
    );

    return res.statusCode == 201 ||
        res.statusCode == 200; // por si Laravel responde 200
  }

  // 🔹 Actualizar inscripción
  Future<bool> update(int id, InscripcionRegularizacion inscripcion) async {
    final res = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(inscripcion.toJson()),
    );

    return res.statusCode == 200;
  }

  // 🔹 Eliminar inscripción
  Future<bool> delete(int id) async {
    final res = await http.delete(Uri.parse('$baseUrl/$id'));
    return res.statusCode == 200;
  }
}
