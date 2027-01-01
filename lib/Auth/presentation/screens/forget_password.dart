import 'package:appointments_projects_app/Auth/presentation/bloc/auth_bloc.dart';
import 'package:appointments_projects_app/Auth/presentation/bloc/auth_state.dart';
import 'package:appointments_projects_app/Auth/presentation/widget/email_text_field.dart';
import 'package:appointments_projects_app/Auth/presentation/widget/reset_password_button.dart';
import 'package:appointments_projects_app/Helpers/app_snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ForgetPassword extends StatefulWidget {
  const ForgetPassword({super.key});

  @override
  State<ForgetPassword> createState() => _ForgetPasswordState();
}

class _ForgetPasswordState extends State<ForgetPassword> {
  // 1. Create a GlobalKey to identify the Form
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      body: BlocListener<AuthBloc, AuthState>(
        listenWhen: (previous, current) =>
            previous.isResetEmailSent != current.isResetEmailSent &&
            current.isResetEmailSent,
        listener: (context, state) {
          AppSnackBar.success(context, "Password reset email has been sent.");

          Navigator.pop(context);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 50.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  "Appointments",
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontSize: 35),
                ),
                SizedBox(height: 30),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: Theme.of(context).colorScheme.surfaceContainer,
                    ),

                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Reset Password",
                              style: Theme.of(
                                context,
                              ).textTheme.titleLarge?.copyWith(fontSize: 24),
                            ),
                            SizedBox(height: 20),
                            Text(
                              "EMAIL ADDRESS",
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.8,
                                  ),
                            ),
                            SizedBox(height: 10),

                            //email field
                            EmailTextField(emailController: _emailController),
                            SizedBox(height: 10),
                            ResetPasswordButton(
                              emailController: _emailController,
                              formKey: _formKey,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
