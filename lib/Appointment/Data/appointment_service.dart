import 'dart:convert';
import 'package:appointments_projects_app/Helpers/api_error.dart';

import 'package:appointments_projects_app/Helpers/api_config.dart';
import 'package:appointments_projects_app/models/dto_appointment.dart';
import 'package:appointments_projects_app/models/dto_slots.dart';
import 'package:http/http.dart' as http;

class AppointmentService {
  static Future<DtoAppointment> addAppointment(
    DtoAppointment appointment,
    String visitorId,
    String profId,
  ) async {
    final response = await http
        .post(
          Uri.parse(
            "${ApiConfig.baseUrl}/Appointments/prof/$profId/visitor/$visitorId",
          ),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(appointment.toJson()),
        )
        .timeout(ApiConfig.requestTimeout);
    if (response.statusCode == 200) {
      return DtoAppointment.fromJson(jsonDecode(response.body));
    }
    throw ApiError.fromResponse(
      response,
      conflictMessage: "Could not book this slot. Choose another time.",
    );
  }

  static Future<List<DtoAppointment>> getAppointments(String uid) async {
    final response = await http
        .get(Uri.parse("${ApiConfig.baseUrl}/Appointments/visitor/$uid"))
        .timeout(ApiConfig.requestTimeout);
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => DtoAppointment.fromJson(json)).toList();
    } else {
      throw ApiError.fromResponse(response);
    }
  }

  static Future<List<DtoAppointment>> getProfAppointments(String profId) async {
    final response = await http
        .get(Uri.parse("${ApiConfig.baseUrl}/Appointments/prof/$profId"))
        .timeout(ApiConfig.requestTimeout);
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => DtoAppointment.fromJson(json)).toList();
    }
    throw ApiError.fromResponse(response);
  }

  static Future<List<DtoSlots>> getAppointmentSlots(
    String profId,
    DateTime date,
  ) async {
    final day =
        "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
    final response = await http
        .get(
          Uri.parse("${ApiConfig.baseUrl}/Appointments/prof/$profId/date/$day"),
        )
        .timeout(ApiConfig.requestTimeout);
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => DtoSlots.fromJson(json, date)).toList();
    }
    throw ApiError.fromResponse(response);
  }

  static Future<DtoAppointment> cancelAppointment(
    int id,
    String? cancellationReason,
  ) async {
    final response = await http
        .patch(
          Uri.parse("${ApiConfig.baseUrl}/Appointments/cancel/$id"),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(cancellationReason),
        )
        .timeout(ApiConfig.requestTimeout);
    if (response.statusCode == 200) {
      return DtoAppointment.fromJson(jsonDecode(response.body));
    }
    throw ApiError.fromResponse(response);
  }

  static Future<DtoAppointment> attendedAppointment(int id) async {
    final response = await http
        .patch(Uri.parse("${ApiConfig.baseUrl}/Appointments/attended/$id"))
        .timeout(ApiConfig.requestTimeout);
    if (response.statusCode == 200) {
      return DtoAppointment.fromJson(jsonDecode(response.body));
    }
    throw ApiError.fromResponse(response);
  }

  static Future<DtoAppointment> noShowAppointment(int id) async {
    final response = await http
        .patch(Uri.parse("${ApiConfig.baseUrl}/Appointments/noShow/$id"))
        .timeout(ApiConfig.requestTimeout);
    if (response.statusCode == 200) {
      return DtoAppointment.fromJson(jsonDecode(response.body));
    }
    throw ApiError.fromResponse(response);
  }
}
