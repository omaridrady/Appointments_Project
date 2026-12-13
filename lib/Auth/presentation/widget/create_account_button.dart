import 'package:appointments_projects_app/Auth/presentation/bloc/auth_bloc.dart';
import 'package:appointments_projects_app/Auth/presentation/bloc/auth_event.dart';
import 'package:appointments_projects_app/Auth/presentation/bloc/auth_state.dart';
import 'package:appointments_projects_app/Auth/presentation/screens/login_screen.dart';
import 'package:appointments_projects_app/models/user_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CreateAccountButton extends StatelessWidget {
  final formKey;
  final emailController;
  final passwordController;
  final nameController;
  final TextEditingController? gpaController;
  final int slotDuration;
  final String officLocation;
  final String phone;
  CreateAccountButton({
    super.key,
    required this.formKey,
    this.emailController,
    this.passwordController,
    required this.nameController,
    this.gpaController,
    this.slotDuration = 10,
    this.officLocation = "",
    this.phone = "",
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) {
                return;
              }
              if (state.isLoading) return;
              switch (state.userType) {
                case enUserType.student:
                  context.read<AuthBloc>().add(
                    RegisterStudent(
                      email: emailController.text.trim(),
                      password: passwordController.text,
                      name: nameController.text.trim(),
                      educationLevel: state.educationalLevel!,
                      // Already checked to be 0-4 by GpaTextField's validator
                      gpa: double.parse(gpaController!.text.trim()),
                    ),
                  );

                case enUserType.professor:
                  context.read<AuthBloc>().add(
                    RegisterProf(
                      email: emailController.text.trim(),
                      password: passwordController.text,
                      name: nameController.text.trim(),
                      educationLevel: state.educationalLevel!,
                      officeLocation: officLocation,
                      slotDuration: slotDuration,
                    ),
                  );

                case enUserType.guest:
                  context.read<AuthBloc>().add(
                    RegisterGuest(
                      email: emailController.text.trim(),
                      password: passwordController.text.trim(),
                      name: nameController.text.trim(),
                      phone: phone,
                    ),
                  );
              }
            },
            child: state.isLoading
                ? SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Theme.of(context).colorScheme.onPrimary,
                      strokeWidth: 2.5,
                    ),
                  )
                : Text(
                    context.read<AuthBloc>().state.userType == enUserType.guest
                        ? "Send OTP"
                        : "Create Account",
                  ),
          ),
        );
      },
    );
  }
}
