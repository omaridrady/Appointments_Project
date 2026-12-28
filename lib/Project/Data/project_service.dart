import 'package:appointments_projects_app/models/dto_project.dart';
import 'dart:convert';

import 'package:appointments_projects_app/Helpers/api_config.dart';
import 'package:appointments_projects_app/models/dto_student_project.dart';
import 'package:http/http.dart' as http;

class ProjectService {
  static Future<DtoProject?> getProjectForCourse(int courseId) async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/Project/course/$courseId"),
    );

    if (response.statusCode == 200) {
      return DtoProject.fromJson(jsonDecode(response.body));
    }

    if (response.statusCode == 404) {
      return null;
    }

    throw Exception(response.body);
  }

  static Future<List<DtoStudentProject>> getStudentProjects(String uid) async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/Project/student/$uid"),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => DtoStudentProject.fromJson(json)).toList();
    }

    throw Exception(response.body);
  }
}
