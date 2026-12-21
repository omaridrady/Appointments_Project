import 'dart:convert';

import 'package:appointments_projects_app/Helpers/api_config.dart';
import 'package:appointments_projects_app/models/dto_blocked_date.dart';
import 'package:appointments_projects_app/models/dto_office_hour.dart';
import 'package:http/http.dart' as http;

class ProfileService {
  static Future<List<DtoOfficeHour>> getOfficeHours(String profId) async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/User/prof/$profId/officehours"),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => DtoOfficeHour.fromJson(json)).toList();
    }
    throw Exception("Could not load office hours ${response.statusCode}");
  }

  static Future<DtoOfficeHour> addOfficeHour(
    DtoOfficeHour officeHour,
    String profId,
  ) async {
    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/User/prof/$profId/officehours"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(officeHour.toJson()),
    );
    if (response.statusCode == 200) {
      return DtoOfficeHour.fromJson(jsonDecode(response.body));
    }
    if (response.statusCode == 400) {
      throw Exception(response.body);
    }
    if (response.statusCode == 409) {
      throw Exception(response.body);
    }
    throw Exception("something went wrong");
  }

  static Future<List<DtoBlockedDate>> getBlockedDates(String profId) async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/User/prof/$profId/blockeddates"),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => DtoBlockedDate.fromJson(json)).toList();
    }
    throw Exception("Could not load blocked dates ${response.statusCode}");
  }

  static Future<DtoBlockedDate> addBlockedDate(
    DtoBlockedDate blockedDate,
    String profId,
  ) async {
    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/User/prof/$profId/blockeddates"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(blockedDate.toJson()),
    );
    if (response.statusCode == 200) {
      return DtoBlockedDate.fromJson(jsonDecode(response.body));
    }
    if (response.statusCode == 400 || response.statusCode == 409) {
      // ASP.NET's own validation errors are JSON objects, not our message
      throw Exception(
        response.body.startsWith('{') ? "Invalid date" : response.body,
      );
    }
    throw Exception("Could not block the date ${response.statusCode}");
  }

  static Future<DtoOfficeHour> editOfficeHour(
    DtoOfficeHour officeHour,
    String profId,
  ) async {
    final response = await http.put(
      Uri.parse(
        "${ApiConfig.baseUrl}/User/prof/$profId/officeHour/${officeHour.id}",
      ),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(officeHour.toJson()),
    );
    if (response.statusCode == 200) {
      return DtoOfficeHour.fromJson(jsonDecode(response.body));
    }
    if (response.statusCode == 400) {
      throw Exception(response.body);
    }
    if (response.statusCode == 409) {
      throw Exception(response.body);
    }
    throw Exception("something went wrong");
  }

  static Future<void> deleteOfficeHour(int id) async {
    final response = await http.delete(
      Uri.parse("${ApiConfig.baseUrl}/User/officeHour/$id"),
    );
    if (response.statusCode == 204) {
      return;
    }
    throw Exception("Could not delete office hour ${response.statusCode}");
  }

  static Future<void> deleteBlockedDate(int id) async {
    final response = await http.delete(
      Uri.parse("${ApiConfig.baseUrl}/User/blockeddate/$id"),
    );
    if (response.statusCode == 204) {
      return;
    }
    throw Exception("Could not delete blocked date ${response.statusCode}");
  }
}
