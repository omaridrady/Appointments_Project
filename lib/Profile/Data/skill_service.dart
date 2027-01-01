import 'dart:convert';

import 'package:appointments_projects_app/Helpers/api_config.dart';
import 'package:appointments_projects_app/Helpers/api_error.dart';
import 'package:appointments_projects_app/models/dto_skill.dart';
import 'package:http/http.dart' as http;

class SkillService {
  static Future<List<DtoSkill>> searchSkills(String name) async {
    final response = await http
        .get(
          Uri.parse(
            "${ApiConfig.baseUrl}/User/skills/search",
          ).replace(queryParameters: {"name": name}),
        )
        .timeout(ApiConfig.requestTimeout);
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => DtoSkill.fromJson(json)).toList();
    }
    throw ApiError.fromResponse(response);
  }

  static Future<List<DtoSkill>> getSkills(String studentId) async {
    final response = await http
        .get(Uri.parse("${ApiConfig.baseUrl}/User/student/$studentId/skills"))
        .timeout(ApiConfig.requestTimeout);
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => DtoSkill.fromJson(json)).toList();
    }
    throw ApiError.fromResponse(response);
  }

  static Future<DtoSkill> addSkill(String studentId, int skillId) async {
    final response = await http
        .post(
          Uri.parse(
            "${ApiConfig.baseUrl}/User/student/$studentId/skills/$skillId",
          ),
        )
        .timeout(ApiConfig.requestTimeout);
    if (response.statusCode == 200) {
      return DtoSkill.fromJson(jsonDecode(response.body));
    }
    throw ApiError.fromResponse(response);
  }

  static Future<void> removeSkill(String studentId, int skillId) async {
    final response = await http
        .delete(
          Uri.parse(
            "${ApiConfig.baseUrl}/User/student/$studentId/skills/$skillId",
          ),
        )
        .timeout(ApiConfig.requestTimeout);
    if (response.statusCode == 204) {
      return;
    }
    throw ApiError.fromResponse(response);
  }
}
