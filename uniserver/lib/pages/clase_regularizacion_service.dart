// lib/services/clase_regularizacion_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

// 👇 import para usar tu URL global
import 'package:uniserver/config.dart';

import '../models/clase_regularizacion_model.dart';

class ClaseRegularizacionService {
  // ============================
  // 🔹 Usa tu URL global
  // ============================
  static String _baseUrl = '${AppConfig.baseUrl}/clases_regularizacion';

  final http.Client _client = http.Client();

  List<ClaseRegularizacion> _parseList(dynamic body) {
    final List<dynamic> data =
    body is List ? body : (body['data'] ?? body);

    return data
        .map((e) => ClaseRegularizacion.fromJson(
      e as Map<String, dynamic>,
    ))
        .toList();
  }

  Future<List<ClaseRegularizacion>> getClases() async {
    final uri = Uri.parse(_baseUrl);
    final resp = await _client.get(uri);

    if (resp.statusCode == 200) {
      final body = jsonDecode(resp.body);
      return _parseList(body);
    } else {
      throw Exception('Error al obtener clases: ${resp.body}');
    }
  }

  Future<List<ClaseRegularizacion>> fetchByProfesor(int profesorId) async {
    final uri = Uri.parse('$_baseUrl?profesor_id=$profesorId');
    final resp = await _client.get(uri);

    if (resp.statusCode == 200) {
      final body = jsonDecode(resp.body);
      return _parseList(body);
    } else {
      throw Exception(
        'Error al obtener clases del profesor ($profesorId): ${resp.body}',
      );
    }
  }

  Future<bool> create(ClaseRegularizacion clase) async {
    final uri = Uri.parse(_baseUrl);
    final resp = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(clase.toJson()),
    );

    if (resp.statusCode == 201 || resp.statusCode == 200) {
      return true;
    } else {
      throw Exception('Error al crear clase: ${resp.body}');
    }
  }

  Future<bool> update(int id, ClaseRegularizacion clase) async {
    final uri = Uri.parse('$_baseUrl/$id');
    final resp = await _client.put(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(clase.toJson()),
    );

    if (resp.statusCode == 200) {
      return true;
    } else {
      throw Exception('Error al actualizar clase: ${resp.body}');
    }
  }

  Future<bool> delete(int id) async {
    final uri = Uri.parse('$_baseUrl/$id');
    final resp = await _client.delete(uri);

    if (resp.statusCode == 200 || resp.statusCode == 204) {
      return true;
    } else {
      throw Exception('Error al eliminar clase: ${resp.body}');
    }
  }
}
