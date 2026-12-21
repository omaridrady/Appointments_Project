import 'dart:convert';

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
    final response = await http.post(
      Uri.parse(
        "${ApiConfig.baseUrl}/Appointments/prof/$profId/visitor/$visitorId",
      ),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(appointment.toJson()),
    );
    if (response.statusCode == 200) {
      return DtoAppointment.fromJson(jsonDecode(response.body));
    }
    throw Exception(response.body);
  }

  static Future<List<DtoAppointment>> getAppointments(String uid) async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/Appointments/visitor/$uid"),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => DtoAppointment.fromJson(json)).toList();
    } else {
      throw Exception(response.body);
    }
  }

  static Future<List<DtoAppointment>> getProfAppointments(String profId) async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/Appointments/prof/$profId"),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => DtoAppointment.fromJson(json)).toList();
    }
    throw Exception(response.body);
  }

  static Future<List<DtoSlots>> getAppointmentSlots(
    String profId,
    DateTime date,
  ) async {
    final day =
        "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/Appointments/prof/$profId/date/$day"),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => DtoSlots.fromJson(json, date)).toList();
    }
    throw Exception(response.body);
  }

  static Future<DtoAppointment> cancelAppointment(
    int id,
    String? cancellationReason,
  ) async {
    final response = await http.patch(
      Uri.parse("${ApiConfig.baseUrl}/Appointments/cancel/$id"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(cancellationReason),
    );
    if (response.statusCode == 200) {
      return DtoAppointment.fromJson(jsonDecode(response.body));
    }
    throw Exception(response.body);
  }

  static Future<DtoAppointment> attendedAppointment(int id) async {
    final response = await http.patch(
      Uri.parse("${ApiConfig.baseUrl}/Appointments/attended/$id"),
    );
    if (response.statusCode == 200) {
      return DtoAppointment.fromJson(jsonDecode(response.body));
    }
    throw Exception(response.body);
  }

  static Future<DtoAppointment> noShowAppointment(int id) async {
    final response = await http.patch(
      Uri.parse("${ApiConfig.baseUrl}/Appointments/noShow/$id"),
    );
    if (response.statusCode == 200) {
      return DtoAppointment.fromJson(jsonDecode(response.body));
    }
    throw Exception(response.body);
  }
}
