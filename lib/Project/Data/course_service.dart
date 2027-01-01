import 'dart:convert';

import 'package:appointments_projects_app/Helpers/api_config.dart';
import 'package:appointments_projects_app/Helpers/api_error.dart';
import 'package:appointments_projects_app/models/dto_prof_course.dart';
import 'package:http/http.dart' as http;

class CourseService {
  static Future<List<DtoProfCourse>> getProfCourses(String profId) async {
    final response = await http
        .get(
          Uri.parse(
            "${ApiConfig.baseUrl}/Course/prof/${Uri.encodeComponent(profId)}",
          ),
        )
        .timeout(ApiConfig.requestTimeout);

    if (response.statusCode == 200) {
      return (jsonDecode(response.body) as List<dynamic>)
          .map((item) => DtoProfCourse.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    throw ApiError.fromResponse(response);
  }
}
