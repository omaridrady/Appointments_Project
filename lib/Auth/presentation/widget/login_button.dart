import 'package:appointments_projects_app/Auth/presentation/bloc/auth_bloc.dart';
import 'package:appointments_projects_app/Auth/presentation/bloc/auth_event.dart';
import 'package:appointments_projects_app/Auth/presentation/bloc/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginButton extends StatelessWidget {
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final GlobalKey<FormState> formKey;
  const  LoginButton({
    super.key,
    required this.emailController,
    required this.passwordController,
    required this.formKey,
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

              context.read<AuthBloc>().add(
                SignInUser(
                  email: emailController.text.trim(),
                  password: passwordController.text,
                ),
              );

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
                    'Sign In',
                  ),
          ),
        );
      },
    );
  }
}
