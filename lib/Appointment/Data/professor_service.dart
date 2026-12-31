import 'dart:convert';
import 'package:appointments_projects_app/Helpers/api_error.dart';

import 'package:appointments_projects_app/Helpers/api_config.dart';
import 'package:appointments_projects_app/models/dto_prof.dart';
import 'package:http/http.dart' as http;

class ProfessorService {
  static Future<List<DtoProf>> getProfessorByName(String name) async {
    final response = await http
        .get(
          Uri.parse(
            "${ApiConfig.baseUrl}/User/prof/search",
          ).replace(queryParameters: {"name": name}),
        )
        .timeout(ApiConfig.requestTimeout);
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => DtoProf.fromJson(json)).toList();
    }
    throw ApiError.fromResponse(response);
  }
}
