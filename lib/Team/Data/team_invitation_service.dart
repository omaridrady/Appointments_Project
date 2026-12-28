import 'dart:convert';
import 'package:appointments_projects_app/models/dto_student_search.dart';
import 'package:appointments_projects_app/Helpers/api_config.dart';
import 'package:appointments_projects_app/models/dto_create_team_request.dart';
import 'package:appointments_projects_app/models/dto_team_request.dart';
import 'package:appointments_projects_app/models/dto_team_invitation.dart';
import 'package:http/http.dart' as http;
import 'package:appointments_projects_app/models/dto_team.dart';

class TeamInvitationService {
  static Future<DtoTeamRequest> addRequest(
    DtoCreateTeamRequest request,
    int courseId,
    String uid,
  ) async {
    final response = await http.post(
      Uri.parse(
        "${ApiConfig.baseUrl}/TeamInvitation/request/course/$courseId/student/$uid",
      ),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(request.toJson()),
    );

    if (response.statusCode == 201) {
      return DtoTeamRequest.fromJson(jsonDecode(response.body));
    }

    throw Exception(response.body);
  }

  static Future<DtoTeamRequest?> getRequestForStudent(
    int courseId,
    String uid,
  ) async {
    final response = await http.get(
      Uri.parse(
        "${ApiConfig.baseUrl}/TeamInvitation/request/course/$courseId/student/$uid",
      ),
    );

    if (response.statusCode == 200) {
      return DtoTeamRequest.fromJson(jsonDecode(response.body));
    }

    if (response.statusCode == 404) {
      return null;
    }

    throw Exception(response.body);
  }

  static Future<void> deleteRequest(int id, String uid) async {
    final response = await http.delete(
      Uri.parse("${ApiConfig.baseUrl}/TeamInvitation/request/$id/student/$uid"),
    );

    if (response.statusCode == 204) {
      return;
    }

    throw Exception(response.body);
  }

  static Future<List<DtoTeamRequest>> getRequestsForCourse(
    int courseId,
    String profId,
  ) async {
    final response = await http.get(
      Uri.parse(
        "${ApiConfig.baseUrl}/TeamInvitation/request/course/$courseId/prof/$profId",
      ),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data.map((json) => DtoTeamRequest.fromJson(json)).toList();
    }

    throw Exception(response.body);
  }

  static Future<List<DtoStudentSearch>> searchStudents(
    int courseId,
    String profId,
    String name,
  ) async {
    final response = await http.get(
      Uri.parse(
        "${ApiConfig.baseUrl}/TeamInvitation/search/course/$courseId/prof/$profId",
      ).replace(queryParameters: {"name": name.trim()}),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data.map((json) => DtoStudentSearch.fromJson(json)).toList();
    }

    throw Exception(response.body);
  }

  static Future<DtoTeamInvitation> sendInvitation(
    int teamId,
    String leaderId,
    String studentId,
  ) async {
    final response = await http.post(
      Uri.parse(
        "${ApiConfig.baseUrl}/TeamInvitation/team/$teamId/leader/$leaderId/student/$studentId",
      ),
    );

    if (response.statusCode == 200) {
      return DtoTeamInvitation.fromJson(jsonDecode(response.body));
    }

    throw Exception(response.body);
  }

  static Future<List<DtoTeamInvitation>> getInvitationsForStudent(
    String uid,
  ) async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/TeamInvitation/student/$uid"),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data.map((json) => DtoTeamInvitation.fromJson(json)).toList();
    }

    throw Exception(response.body);
  }

  static Future<DtoTeam> acceptInvitation(int id, String uid) async {
    final response = await http.patch(
      Uri.parse("${ApiConfig.baseUrl}/TeamInvitation/$id/student/$uid/accept"),
    );

    if (response.statusCode == 200) {
      return DtoTeam.fromJson(jsonDecode(response.body));
    }

    throw Exception(response.body);
  }

  static Future<void> declineInvitation(int id, String uid) async {
    final response = await http.patch(
      Uri.parse("${ApiConfig.baseUrl}/TeamInvitation/$id/student/$uid/decline"),
    );

    if (response.statusCode == 204) {
      return;
    }

    throw Exception(response.body);
  }
}
