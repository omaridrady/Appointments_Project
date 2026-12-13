import 'dart:convert';

import 'package:appointments_projects_app/Helpers/api_config.dart';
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
      body: jsonEncode(officeHour.toJson())
    );
    if(response.statusCode == 200){
      return DtoOfficeHour.fromJson(jsonDecode(response.body));
    }
    if(response.statusCode == 400){
      throw Exception(response.body);
    }
    if(response.statusCode == 409){
      throw Exception(response.body);
    }
    throw Exception("something went wrong");
  }
}
