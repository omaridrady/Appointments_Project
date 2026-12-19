import 'package:appointments_projects_app/models/user_type.dart';

abstract class AuthEvent {}

class SignInUser extends AuthEvent {
  final String email;
  final String password;

  SignInUser({required this.email, required this.password});
}

class ResetPassword extends AuthEvent {
  final String email;
  ResetPassword({required this.email});
}

class RegisterStudent extends AuthEvent {
  final String email;
  final String password;
  final String name;
  final enEducationalLevel educationLevel;
  final double gpa;

  RegisterStudent({
    required this.email,
    required this.password,
    required this.name,
    required this.educationLevel,
    required this.gpa,
  });
}

class RegisterProf extends AuthEvent {
  final String email;
  final String password;
  final String name;
  final int slotDuration;
  final String officeLocation;
  final enEducationalLevel educationLevel;

  RegisterProf({
    required this.email,
    required this.password,
    required this.name,
    required this.officeLocation,
    required this.slotDuration,
    required this.educationLevel,
  });
}

class RegisterGuest extends AuthEvent {
  final String email;
  final String password;
  final String name;
  final String phone;

  RegisterGuest({
    required this.email,
    required this.password,
    required this.name,
    required this.phone,
  });
}

class EducationLevelChanged extends AuthEvent {
  final enEducationalLevel? educationalLevel;
  EducationLevelChanged({this.educationalLevel});
}
