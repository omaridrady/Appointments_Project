import 'dart:convert';

import 'package:appointments_projects_app/Helpers/api_config.dart';
import 'package:appointments_projects_app/models/dtoGuest.dart';
import 'package:appointments_projects_app/models/dto_prof.dart';
import 'package:appointments_projects_app/models/dto_student.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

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
}
