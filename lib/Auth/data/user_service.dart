import 'dart:convert';

import 'package:appointments_projects_app/Helpers/api_config.dart';
import 'package:appointments_projects_app/Helpers/api_error.dart';
import 'package:appointments_projects_app/models/dtoGuest.dart';
import 'package:appointments_projects_app/models/dto_prof.dart';
import 'package:appointments_projects_app/models/dto_student.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class UserService {
  static Future<String> _createAccountInFireBase(
    String email,
    String password,
  ) async {
    UserCredential? userData = await FirebaseAuth.instance
        .createUserWithEmailAndPassword(email: email, password: password);

    await userData.user!.sendEmailVerification();

    return userData.user!.uid;
  }

  static Future<void> logOut() async {
    await FirebaseAuth.instance.signOut();

    // The user is already signed out here, so a failure doesn't stop the logout
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('uid');
    } catch (_) {
      debugPrint('Could not remove the cached user id.');
    }
  }

  static Future<DtoStudent> addStudent({
    required DtoStudent student,
    required String email,
    required String password,
  }) async {
    student.id = await _createAccountInFireBase(email, password);

    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/User/student'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(student.toJson()),
    );
    if (response.statusCode == 201) {
      return DtoStudent.fromJson(jsonDecode(response.body));
    }
    if (response.statusCode == 409) {
      throw Exception("This account already exist");
    }
    throw Exception('Registration failed (${response.statusCode})');
  }

  static Future<DtoProf?> addProf({
    required DtoProf prof,
    required String email,
    required String password,
  }) async {
    prof.id = await _createAccountInFireBase(email, password);

    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/User/prof'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(prof.toJson()),
    );
    if (response.statusCode == 201) {
      return DtoProf.fromJson(jsonDecode(response.body));
    }
    if (response.statusCode == 409) {
      throw Exception("This account already exist");
    }
    throw Exception('Registration failed (${response.statusCode})');
  }

  static Future<DtoGuest?> addGuest({
    required DtoGuest guest,
    required String email,
    required String password,
  }) async {
    guest.id = await _createAccountInFireBase(email, password);

    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/User/guest'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(guest.toJson()),
    );
    if (response.statusCode == 201) {
      return DtoGuest.fromJson(jsonDecode(response.body));
    }
    if (response.statusCode == 409) {
      throw Exception("This account already exist");
    }
    throw Exception('Registration failed (${response.statusCode})');
  }

  static Future<DtoStudent> getStudent(String id) async {
    final response = await http
        .get(Uri.parse('${ApiConfig.baseUrl}/User/student/$id'))
        .timeout(ApiConfig.requestTimeout);
    if (response.statusCode == 200) {
      return DtoStudent.fromJson(jsonDecode(response.body));
    }
    throw ApiError.fromResponse(response);
  }

  static Future<DtoProf> getProf(String id) async {
    final response = await http
        .get(Uri.parse('${ApiConfig.baseUrl}/User/prof/$id'))
        .timeout(ApiConfig.requestTimeout);
    if (response.statusCode == 200) {
      return DtoProf.fromJson(jsonDecode(response.body));
    }
    throw ApiError.fromResponse(response);
  }

  static Future<DtoGuest> getGuest(String id) async {
    final response = await http
        .get(Uri.parse('${ApiConfig.baseUrl}/User/guest/$id'))
        .timeout(ApiConfig.requestTimeout);
    if (response.statusCode == 200) {
      return DtoGuest.fromJson(jsonDecode(response.body));
    }
    throw ApiError.fromResponse(response);
  }
}
