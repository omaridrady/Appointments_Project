import 'package:appointments_projects_app/Auth/data/user_service.dart';
import 'package:appointments_projects_app/models/dtoGuest.dart';
import 'package:appointments_projects_app/models/dto_prof.dart';
import 'package:appointments_projects_app/models/dto_student.dart';
import 'package:appointments_projects_app/models/user_type.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required enUserType userType})
    : super(AuthState(userType: userType)) {
    on<SignInUser>((event, emit) async {
      emit(
        state.copyWith(
          isLoading: true,
          errorMessage: () => null,
          isSuccess: false,
        ),
      );
      try {
        final userData = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: event.email,
          password: event.password,
        );
        if (userData.user != null) {
          if (userData.user!.emailVerified) {
            final SharedPreferences prefs =
                await SharedPreferences.getInstance();

            await prefs.setString("uid", userData.user!.uid);

            emit(
              state.copyWith(
                userId: userData.user!.uid,
                isSuccess: true,
                isLoading: false,
              ),
            );
          } else {
            emit(
              state.copyWith(
                errorMessage: () => "Please verify your email first",
                isLoading: false,
              ),
            );
          }
        } else {
          emit(
            state.copyWith(
              errorMessage: () => "User Not Found!",
              isLoading: false,
            ),
          );
        }
      } on FirebaseAuthException catch (e) {
        String error = "An error occurred";

        if (e.code == 'user-not-found' ||
            e.code == 'wrong-password' ||
            e.code == 'invalid-credential') {
          error = "Incorrect email or password.";
        } else if (e.code == 'invalid-email') {
          error = "Invalid email format";
        } else if (e.code == 'user-disabled') {
          error = "This account has been disabled";
        } else if (e.code == 'too-many-requests') {
          error = "Too many login attempts. Please try again later";
        } else if (e.code == 'network-request-failed') {
          error = "Network error. Please check your internet connection";
        } else {
          error = e.message ?? "Login failed";
        }
        emit(state.copyWith(errorMessage: () => error, isLoading: false));
      }
    });

    on<ResetPassword>((event, emit) async {
      emit(
        state.copyWith(
          isLoading: true,
          errorMessage: () => null,
          isResetEmailSent: false,
        ),
      );
      try {
        await FirebaseAuth.instance.sendPasswordResetEmail(email: event.email);
        emit(state.copyWith(isLoading: false, isResetEmailSent: true));
      } on FirebaseAuthException catch (e) {
        String error = "An error occurred";

        if (e.code == 'user-not-found') {
          error = "No account found with this email";
        } else if (e.code == 'invalid-email') {
          error = "Invalid email format";
        } else if (e.code == 'too-many-requests') {
          error = "Too many attempts. Please try again later";
        } else if (e.code == 'network-request-failed') {
          error = "Network error. Please check your internet connection";
        } else {
          error = e.message ?? "Could not send the email";
        }
        emit(state.copyWith(errorMessage: () => error, isLoading: false));
      }
    });
    on<RegisterStudent>((event, emit) async {
      emit(state.copyWith(isLoading: true, isRegistered: false));
      DtoStudent student = DtoStudent(
        name: event.name,
        educationLevel: event.educationLevel,
      );
      try {
        await UserService.addStudent(
          student: student,
          email: event.email,
          password: event.password,
        );
        emit(state.copyWith(isLoading: false, isRegistered: true));
      } on FirebaseAuthException catch (e) {
        String error = "An error occurred";

        if (e.code == 'user-not-found') {
          error = "No account found with this email";
        } else if (e.code == 'wrong-password') {
          error = "Incorrect password";
        } else if (e.code == 'invalid-email') {
          error = "Invalid email format";
        } else if (e.code == 'user-disabled') {
          error = "This account has been disabled";
        } else if (e.code == 'too-many-requests') {
          error = "Too many login attempts. Please try again later";
        } else if (e.code == 'network-request-failed') {
          error = "Network error. Please check your internet connection";
        } else {
          error = e.message ?? "Login failed";
        }
        emit(state.copyWith(errorMessage: () => error, isLoading: false));
      }
    });
    on<RegisterProf>((event, emit) async {
      emit(state.copyWith(isLoading: true, isRegistered: false));
      DtoProf prof = DtoProf(
        name: event.name,
        educationLevel: event.educationLevel,
        slotDuration: event.slotDuration,
        officeLocation: event.officeLocation,
      );
      try {
        await UserService.addProf(
          prof: prof,
          email: event.email,
          password: event.password,
        );
        emit(state.copyWith(isLoading: false, isRegistered: true));
      } on FirebaseAuthException catch (e) {
        String error = "An error occurred";

        if (e.code == 'user-not-found') {
          error = "No account found with this email";
        } else if (e.code == 'wrong-password') {
          error = "Incorrect password";
        } else if (e.code == 'invalid-email') {
          error = "Invalid email format";
        } else if (e.code == 'user-disabled') {
          error = "This account has been disabled";
        } else if (e.code == 'too-many-requests') {
          error = "Too many login attempts. Please try again later";
        } else if (e.code == 'network-request-failed') {
          error = "Network error. Please check your internet connection";
        } else {
          error = e.message ?? "Login failed";
        }
        emit(state.copyWith(errorMessage: () => error, isLoading: false));
      }
    });

    on<RegisterGuest>((event, emit) async {
      emit(state.copyWith(isLoading: true, isRegistered: false));
      DtoGuest guest = DtoGuest(name: event.name, phone: event.phone);
      try {
        await UserService.addGuest(
          guest: guest,
          email: event.email,
          password: event.password,
        );
        emit(state.copyWith(isLoading: false, isRegistered: true));
      } on FirebaseAuthException catch (e) {
        String error = "An error occurred";

        if (e.code == 'user-not-found') {
          error = "No account found with this email";
        } else if (e.code == 'wrong-password') {
          error = "Incorrect password";
        } else if (e.code == 'invalid-email') {
          error = "Invalid email format";
        } else if (e.code == 'user-disabled') {
          error = "This account has been disabled";
        } else if (e.code == 'too-many-requests') {
          error = "Too many login attempts. Please try again later";
        } else if (e.code == 'network-request-failed') {
          error = "Network error. Please check your internet connection";
        } else {
          error = e.message ?? "Login failed";
        }
        emit(state.copyWith(errorMessage: () => error, isLoading: false));
      }
    });
    on<EducationLevelChanged>((event, emit) {
      emit(state.copyWith(educationLevel: event.educationalLevel));
    });
  }
}
