import 'package:flutter/material.dart';

class EmailTextField extends StatelessWidget {
  final TextEditingController emailController;

  const EmailTextField({super.key, required this.emailController});

  static final RegExp emailRegex = RegExp(
    r'^[^\s@]+@[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}$',
  );

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      validator: (value) {
        final email = value?.trim() ?? "";

        if (email.isEmpty) {
          return "Email is required";
        }

        if (!emailRegex.hasMatch(email)) {
          return "Please enter a valid email";
        }

        return null;
      },
      decoration: const InputDecoration(
        hintText: "name@gmail.com",
        prefixIcon: Icon(Icons.mail_outline),
      ),
      controller: emailController,
    );
  }
}
