import 'package:appointments_projects_app/models/dto_create_project.dart';
import 'package:appointments_projects_app/models/dto_create_milestone.dart';
import 'package:appointments_projects_app/models/dto_milestone.dart';
import 'package:appointments_projects_app/models/dto_project.dart';
import 'dart:convert';

import 'package:appointments_projects_app/Helpers/api_config.dart';
import 'package:appointments_projects_app/models/dto_student_project.dart';
import 'package:http/http.dart' as http;

class ProjectService {
  static Future<DtoProject> addProject(
    DtoCreateProject project,
    int courseId,
  ) async {
    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/Project/course/$courseId"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(project.toJson()),
    );

    if (response.statusCode == 201) {
      return DtoProject.fromJson(jsonDecode(response.body));
    }

    throw Exception(
      response.body.isEmpty ? "Failed to create project" : response.body,
    );
  }

  static Future<DtoProject> editProject(
    int id,
    DtoCreateProject project,
  ) async {
    final response = await http.put(
      Uri.parse("${ApiConfig.baseUrl}/Project/$id"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(project.toJson()),
    );

    if (response.statusCode == 200) {
      return DtoProject.fromJson(jsonDecode(response.body));
    }

    throw Exception(
      response.body.isEmpty ? "Failed to update project" : response.body,
    );
  }

  static Future<DtoMilestone> addMilestone(
    DtoCreateMilestone milestone,
    int projectId,
  ) async {
    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/Project/$projectId/milestone"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(milestone.toJson()),
    );

    if (response.statusCode == 200) {
      return DtoMilestone.fromJson(jsonDecode(response.body));
    }

    throw Exception(
      response.body.isEmpty ? "Failed to add phase" : response.body,
    );
  }

  static Future<DtoMilestone> editMilestone(
    int id,
    DtoCreateMilestone milestone,
  ) async {
    final response = await http.put(
      Uri.parse("${ApiConfig.baseUrl}/Project/milestone/$id"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(milestone.toJson()),
    );

    if (response.statusCode == 200) {
      return DtoMilestone.fromJson(jsonDecode(response.body));
    }

    throw Exception(
      response.body.isEmpty ? "Failed to update phase" : response.body,
    );
  }

  static Future<void> deleteMilestone(int id) async {
    final response = await http.delete(
      Uri.parse("${ApiConfig.baseUrl}/Project/milestone/$id"),
    );

    if (response.statusCode == 204) {
      return;
    }

    throw Exception(
      response.body.isEmpty ? "Failed to delete phase" : response.body,
    );
  }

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
