
import 'package:appointments_projects_app/models/user_type.dart';

class AuthState {
  bool isLoading;
  bool isSuccess;
  bool isRegistered;
  bool isResetEmailSent;
  String? errorMessage;
  String? userId;
  final enUserType userType;
  enEducationalLevel? educationalLevel;
  AuthState({
    this.isLoading = false,
    this.isSuccess = false,
    this.errorMessage,
    this.userId,
    required this.userType,
    this.isRegistered = false,
    this.isResetEmailSent = false,
    this.educationalLevel,
  });

  AuthState copyWith({
    bool? isLoading,
    bool? isSuccess,
    String? Function()? errorMessage,
    String? userId,
    bool?isRegistered,
    bool? isResetEmailSent,
    enEducationalLevel? educationLevel
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      userId: userId ?? this.userId,
      isSuccess: isSuccess ?? this.isSuccess,
      userType: userType,
      isRegistered: isRegistered ?? this.isRegistered,
      isResetEmailSent: isResetEmailSent ?? this.isResetEmailSent,
      educationalLevel: educationLevel ?? this.educationalLevel,
    );
  }
}