import 'dart:convert';

import 'package:appointments_projects_app/Helpers/api_config.dart';
import 'package:appointments_projects_app/Helpers/api_error.dart';
import 'package:appointments_projects_app/models/dto_blocked_date.dart';
import 'package:appointments_projects_app/models/dto_office_hour.dart';
import 'package:http/http.dart' as http;

class ProfileService {
  static Future<List<DtoOfficeHour>> getOfficeHours(String profId) async {
    final response = await http
        .get(Uri.parse("${ApiConfig.baseUrl}/User/prof/$profId/officehours"))
        .timeout(ApiConfig.requestTimeout);
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => DtoOfficeHour.fromJson(json)).toList();
    }
    throw ApiError.fromResponse(response);
  }

  static Future<DtoOfficeHour> addOfficeHour(
    DtoOfficeHour officeHour,
    String profId,
  ) async {
    final response = await http
        .post(
          Uri.parse("${ApiConfig.baseUrl}/User/prof/$profId/officehours"),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(officeHour.toJson()),
        )
        .timeout(ApiConfig.requestTimeout);
    if (response.statusCode == 200) {
      return DtoOfficeHour.fromJson(jsonDecode(response.body));
    }
    throw ApiError.fromResponse(response);
  }

  static Future<List<DtoBlockedDate>> getBlockedDates(String profId) async {
    final response = await http
        .get(Uri.parse("${ApiConfig.baseUrl}/User/prof/$profId/blockeddates"))
        .timeout(ApiConfig.requestTimeout);
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => DtoBlockedDate.fromJson(json)).toList();
    }
    throw ApiError.fromResponse(response);
  }

  static Future<DtoBlockedDate> addBlockedDate(
    DtoBlockedDate blockedDate,
    String profId,
  ) async {
    final response = await http
        .post(
          Uri.parse("${ApiConfig.baseUrl}/User/prof/$profId/blockeddates"),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(blockedDate.toJson()),
        )
        .timeout(ApiConfig.requestTimeout);
    if (response.statusCode == 200) {
      return DtoBlockedDate.fromJson(jsonDecode(response.body));
    }
    throw ApiError.fromResponse(response);
  }

  static Future<DtoOfficeHour> editOfficeHour(
    DtoOfficeHour officeHour,
    String profId,
  ) async {
    final response = await http
        .put(
          Uri.parse(
            "${ApiConfig.baseUrl}/User/prof/$profId/officeHour/${officeHour.id}",
          ),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(officeHour.toJson()),
        )
        .timeout(ApiConfig.requestTimeout);
    if (response.statusCode == 200) {
      return DtoOfficeHour.fromJson(jsonDecode(response.body));
    }
    throw ApiError.fromResponse(response);
  }

  static Future<void> deleteOfficeHour(int id) async {
    final response = await http
        .delete(Uri.parse("${ApiConfig.baseUrl}/User/officeHour/$id"))
        .timeout(ApiConfig.requestTimeout);
    if (response.statusCode == 204) {
      return;
    }
    throw ApiError.fromResponse(response);
  }

  static Future<void> deleteBlockedDate(int id) async {
    final response = await http
        .delete(Uri.parse("${ApiConfig.baseUrl}/User/blockeddate/$id"))
        .timeout(ApiConfig.requestTimeout);
    if (response.statusCode == 204) {
      return;
    }
    throw ApiError.fromResponse(response);
  }
}
