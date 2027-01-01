import 'package:appointments_projects_app/models/dto_prof_team.dart';
import 'dart:convert';

import 'package:appointments_projects_app/Helpers/api_config.dart';
import 'package:appointments_projects_app/Helpers/api_error.dart';
import 'package:appointments_projects_app/models/dto_create_team.dart';
import 'package:appointments_projects_app/models/dto_team.dart';
import 'package:http/http.dart' as http;

class TeamService {
  static Future<List<DtoProfTeam>> assignRandomTeams(
    int courseId,
    String profId,
    int teamSize,
  ) async {
    final response = await http
        .post(
          Uri.parse(
            "${ApiConfig.baseUrl}/Team/course/$courseId/prof/${Uri.encodeComponent(profId)}/random/$teamSize",
          ),
        )
        .timeout(ApiConfig.requestTimeout);

    if (response.statusCode == 200) {
      return (jsonDecode(response.body) as List<dynamic>)
          .map((item) => DtoProfTeam.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    throw ApiError.fromResponse(response);
  }

  static Future<List<DtoProfTeam>> getTeamsForProf(
    int courseId,
    String profId,
  ) async {
    final response = await http
        .get(
          Uri.parse(
            "${ApiConfig.baseUrl}/Team/course/$courseId/prof/${Uri.encodeComponent(profId)}",
          ),
        )
        .timeout(ApiConfig.requestTimeout);

    if (response.statusCode == 200) {
      return (jsonDecode(response.body) as List<dynamic>)
          .map((item) => DtoProfTeam.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    throw ApiError.fromResponse(response);
  }

  static Future<DtoTeam> addTeam(
    DtoCreateTeam team,
    int projectId,
    String uid,
  ) async {
    final response = await http
        .post(
          Uri.parse(
            "${ApiConfig.baseUrl}/Team/project/$projectId/student/$uid",
          ),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode(team.toJson()),
        )
        .timeout(ApiConfig.requestTimeout);

    if (response.statusCode == 201) {
      return DtoTeam.fromJson(jsonDecode(response.body));
    }

    throw ApiError.fromResponse(response);
  }

  static Future<DtoTeam> getTeam(int id) async {
    final response = await http
        .get(Uri.parse("${ApiConfig.baseUrl}/Team/$id"))
        .timeout(ApiConfig.requestTimeout);

    if (response.statusCode == 200) {
      return DtoTeam.fromJson(jsonDecode(response.body));
    }

    throw ApiError.fromResponse(response);
  }

  static Future<void> leaveTeam(int teamId, String uid) async {
    final response = await http
        .delete(Uri.parse("${ApiConfig.baseUrl}/Team/$teamId/student/$uid"))
        .timeout(ApiConfig.requestTimeout);

    if (response.statusCode == 204) {
      return;
    }

    throw ApiError.fromResponse(response);
  }

  static Future<void> removeMember(
    int teamId,
    String leaderId,
    String studentId,
  ) async {
    final response = await http
        .delete(
          Uri.parse(
            "${ApiConfig.baseUrl}/Team/$teamId/leader/$leaderId/member/$studentId",
          ),
        )
        .timeout(ApiConfig.requestTimeout);

    if (response.statusCode == 204) {
      return;
    }

    throw ApiError.fromResponse(response);
  }

  static Future<void> changeLeader(
    int teamId,
    String leaderId,
    String newLeaderId,
  ) async {
    final response = await http
        .patch(
          Uri.parse(
            "${ApiConfig.baseUrl}/Team/$teamId/leader/$leaderId/newLeader/$newLeaderId",
          ),
        )
        .timeout(ApiConfig.requestTimeout);

    if (response.statusCode == 204) {
      return;
    }

    throw ApiError.fromResponse(response);
  }
}
