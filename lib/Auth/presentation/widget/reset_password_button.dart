import 'package:appointments_projects_app/Auth/presentation/bloc/auth_bloc.dart';
import 'package:appointments_projects_app/Auth/presentation/bloc/auth_event.dart';
import 'package:appointments_projects_app/Auth/presentation/bloc/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ResetPasswordButton extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  const ResetPasswordButton({
    super.key,
    required this.emailController,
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
              if (state.isLoading) return;
              if (!formKey.currentState!.validate()) {
                return;
              }
              context.read<AuthBloc>().add(
                ResetPassword(email: emailController.text.trim()),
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
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Send Reset Link'),
                      SizedBox(width: 10),
                      Icon(Icons.arrow_forward_rounded),
                    ],
                  ),
          ),
        );
      },
    );
  }
}
