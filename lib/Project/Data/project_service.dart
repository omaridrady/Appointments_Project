import 'package:appointments_projects_app/models/dto_create_project.dart';
import 'package:appointments_projects_app/models/dto_create_milestone.dart';
import 'package:appointments_projects_app/models/dto_milestone.dart';
import 'package:appointments_projects_app/models/dto_project.dart';
import 'dart:convert';

import 'package:appointments_projects_app/Helpers/api_config.dart';
import 'package:appointments_projects_app/Helpers/api_error.dart';
import 'package:appointments_projects_app/models/dto_student_project.dart';
import 'package:http/http.dart' as http;

class ProjectService {
  static Future<DtoProject> addProject(
    DtoCreateProject project,
    int courseId,
  ) async {
    final response = await http
        .post(
          Uri.parse("${ApiConfig.baseUrl}/Project/course/$courseId"),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode(project.toJson()),
        )
        .timeout(ApiConfig.requestTimeout);

    if (response.statusCode == 201) {
      return DtoProject.fromJson(jsonDecode(response.body));
    }

    throw ApiError.fromResponse(response);
  }

  static Future<DtoProject> editProject(
    int id,
    DtoCreateProject project,
  ) async {
    final response = await http
        .put(
          Uri.parse("${ApiConfig.baseUrl}/Project/$id"),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode(project.toJson()),
        )
        .timeout(ApiConfig.requestTimeout);

    if (response.statusCode == 200) {
      return DtoProject.fromJson(jsonDecode(response.body));
    }

    throw ApiError.fromResponse(response);
  }

  static Future<DtoMilestone> addMilestone(
    DtoCreateMilestone milestone,
    int projectId,
  ) async {
    final response = await http
        .post(
          Uri.parse("${ApiConfig.baseUrl}/Project/$projectId/milestone"),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode(milestone.toJson()),
        )
        .timeout(ApiConfig.requestTimeout);

    if (response.statusCode == 200) {
      return DtoMilestone.fromJson(jsonDecode(response.body));
    }

    throw ApiError.fromResponse(response);
  }

  static Future<DtoMilestone> editMilestone(
    int id,
    DtoCreateMilestone milestone,
  ) async {
    final response = await http
        .put(
          Uri.parse("${ApiConfig.baseUrl}/Project/milestone/$id"),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode(milestone.toJson()),
        )
        .timeout(ApiConfig.requestTimeout);

    if (response.statusCode == 200) {
      return DtoMilestone.fromJson(jsonDecode(response.body));
    }

    throw ApiError.fromResponse(response);
  }

  static Future<void> deleteMilestone(int id) async {
    final response = await http
        .delete(Uri.parse("${ApiConfig.baseUrl}/Project/milestone/$id"))
        .timeout(ApiConfig.requestTimeout);

    if (response.statusCode == 204) {
      return;
    }

    throw ApiError.fromResponse(response);
  }

  static Future<DtoProject?> getProjectForCourse(int courseId) async {
    final response = await http
        .get(Uri.parse("${ApiConfig.baseUrl}/Project/course/$courseId"))
        .timeout(ApiConfig.requestTimeout);

    if (response.statusCode == 200) {
      return DtoProject.fromJson(jsonDecode(response.body));
    }

    if (response.statusCode == 404) {
      return null;
    }

    throw ApiError.fromResponse(response);
  }

  static Future<List<DtoStudentProject>> getStudentProjects(String uid) async {
    final response = await http
        .get(Uri.parse("${ApiConfig.baseUrl}/Project/student/$uid"))
        .timeout(ApiConfig.requestTimeout);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => DtoStudentProject.fromJson(json)).toList();
    }

    throw ApiError.fromResponse(response);
  }
}
