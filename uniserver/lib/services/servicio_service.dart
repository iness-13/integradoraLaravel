import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../config.dart';
import '../models/servicio_model.dart';

class ServicioService {
  // ==============================================
  // 🔗 URL GLOBAL DESDE AppConfig
  // ==============================================
  static String get baseUrl => "${AppConfig.baseUrl}/servicio-social";
  static String get baseStorageUrl => "${AppConfig.baseUrl.replaceAll('/api', '')}/storage/";

  // ==============================================
  // GET LISTA
  // ==============================================
  Future<List<Servicio>> getServicios() async {
    final res = await http.get(Uri.parse(baseUrl));

    if (res.statusCode != 200) {
      throw Exception("Error GET: ${res.statusCode}");
    }

    final decoded = json.decode(res.body);

    if (decoded is List) {
      return decoded.map((e) => Servicio.fromJson(e)).toList();
    }

    if (decoded is Map && decoded["data"] is List) {
      return (decoded["data"] as List)
          .map((e) => Servicio.fromJson(e))
          .toList();
    }

    return [];
  }

  // ==============================================
  // CREATE (Multipart)
  // ==============================================
  Future<Servicio> createServicio(
      Map<String, String> fields,
      XFile? imageFile,
      ) async {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse(baseUrl),
    );

    // Campos normales
    fields.forEach((k, v) => request.fields[k] = v);

    // Imagen
    if (imageFile != null) {
      if (kIsWeb) {
        final bytes = await imageFile.readAsBytes();
        request.files.add(
          http.MultipartFile.fromBytes(
            'imagen',
            bytes,
            filename: imageFile.name,
          ),
        );
      } else {
        request.files.add(
          await http.MultipartFile.fromPath('imagen', imageFile.path),
        );
      }
    }

    final streamed = await request.send();
    final resp = await http.Response.fromStream(streamed);
    final decoded = json.decode(resp.body);

    if (resp.statusCode >= 200 && resp.statusCode < 300) {
      return Servicio.fromJson(decoded);
    }

    throw Exception(
      "Error creando servicio: ${resp.statusCode} - ${resp.body}",
    );
  }

  // ==============================================
  // UPDATE
  // ==============================================
  Future<Servicio> updateServicio(
      int id,
      Map<String, String> fields,
      XFile? imageFile,
      ) async {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/$id'),
    );

    request.fields['_method'] = 'PUT';

    // Campos normales
    fields.forEach((k, v) => request.fields[k] = v);

    // Imagen
    if (imageFile != null) {
      if (kIsWeb) {
        final bytes = await imageFile.readAsBytes();
        request.files.add(
          http.MultipartFile.fromBytes(
            'imagen',
            bytes,
            filename: imageFile.name,
          ),
        );
      } else {
        request.files.add(
          await http.MultipartFile.fromPath('imagen', imageFile.path),
        );
      }
    }

    final streamed = await request.send();
    final resp = await http.Response.fromStream(streamed);
    final decoded = json.decode(resp.body);

    if (resp.statusCode == 200) {
      return Servicio.fromJson(decoded);
    }

    throw Exception(
      "Error actualizando: ${resp.statusCode} - ${resp.body}",
    );
  }

  // ==============================================
  // DELETE
  // ==============================================
  Future<void> deleteServicio(int id) async {
    final res = await http.delete(Uri.parse('$baseUrl/$id'));

    if (res.statusCode != 200 && res.statusCode != 204) {
      throw Exception("Error DELETE: ${res.statusCode}");
    }
  }
}
