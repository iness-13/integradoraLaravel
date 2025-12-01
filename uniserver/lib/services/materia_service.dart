import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';   // 👈 IMPORTANTE
import '../models/materia_model.dart';

class MateriaService {
  // 👇 Ahora usa tu variable global correcta
  final String baseUrl = "${AppConfig.baseUrl}/materias";

  Future<List<Materia>> getMaterias() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      final List materias =
      data is Map && data.containsKey('data') ? data['data'] : data;

      return materias.map((e) => Materia.fromJson(e)).toList();
    } else {
      throw Exception('Error al obtener materias');
    }
  }

  Future<bool> createMateria(Materia materia) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(materia.toJson()),
    );

    return response.statusCode == 201;
  }

  Future<bool> updateMateria(int id, Materia materia) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(materia.toJson()),
    );

    return response.statusCode == 200;
  }

  Future<bool> deleteMateria(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));

    return response.statusCode == 200;
  }
}
