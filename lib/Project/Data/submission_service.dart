import 'dart:convert';
import 'dart:typed_data';

import 'package:appointments_projects_app/Helpers/api_config.dart';
import 'package:appointments_projects_app/Helpers/api_error.dart';
import 'package:appointments_projects_app/models/dto_create_submission.dart';
import 'package:appointments_projects_app/models/dto_submission.dart';
import 'package:appointments_projects_app/models/dto_team_milestone.dart';
import 'package:http/http.dart' as http;

class SubmissionService {
  // Files take longer than the other requests
  static const _fileTimeout = Duration(minutes: 2);

  static Future<List<DtoTeamMilestone>> getTeamMilestones(int teamId) async {
    final response = await http
        .get(Uri.parse("${ApiConfig.baseUrl}/Submission/team/$teamId"))
        .timeout(ApiConfig.requestTimeout);
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => DtoTeamMilestone.fromJson(json)).toList();
    }
    throw ApiError.fromResponse(response);
  }

  // Files can't be sent as JSON, so this request is multipart/form-data
  static Future<DtoSubmission> addSubmission(
    DtoCreateSubmission submission,
    int teamId,
    int milestoneId,
    String studentId,
  ) async {
    final request = http.MultipartRequest(
      "POST",
      Uri.parse(
        "${ApiConfig.baseUrl}/Submission/team/$teamId/milestone/$milestoneId/student/$studentId",
      ),
    );

    if (submission.description != null) {
      request.fields["description"] = submission.description!;
    }
    for (final file in submission.files) {
      request.files.add(
        http.MultipartFile.fromBytes(
          "files", // the same name as in dtoCreateSubmission
          file.bytes,
          filename: file.fileName,
        ),
      );
    }

    final response = await http.Response.fromStream(
      await request.send().timeout(_fileTimeout),
    );
    if (response.statusCode == 201) {
      return DtoSubmission.fromJson(jsonDecode(response.body));
    }
    throw ApiError.fromResponse(response);
  }

  static Future<void> addComment(
    int submissionId,
    String profId,
    String comment,
  ) async {
    final response = await http
        .patch(
          Uri.parse(
            "${ApiConfig.baseUrl}/Submission/$submissionId/prof/$profId/comment",
          ),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(comment),
        )
        .timeout(ApiConfig.requestTimeout);
    if (response.statusCode == 204) {
      return;
    }
    throw ApiError.fromResponse(response);
  }

  static Future<Uint8List> getFile(int fileId, String userId) async {
    final response = await http
        .get(
          Uri.parse(
            "${ApiConfig.baseUrl}/Submission/file/$fileId/user/$userId",
          ),
        )
        .timeout(_fileTimeout);
    if (response.statusCode == 200) {
      return response.bodyBytes;
    }
    throw ApiError.fromResponse(response);
  }
}
