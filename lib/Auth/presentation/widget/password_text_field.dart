import 'package:flutter/material.dart';

class PasswordTextField extends StatefulWidget {
  final TextEditingController passwordController;

  PasswordTextField({super.key, required this.passwordController});

  @override
  State<PasswordTextField> createState() => _PasswordTextFieldState();
}

class _PasswordTextFieldState extends State<PasswordTextField> {
  bool _isObscure = true;
  final RegExp passRegex = RegExp(r'^(?=.*[A-Za-z])(?=.*\d)[A-Za-z\d]{8,}$');
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Password is required";
        }

        if (value.length < 8) {
          return "Use at least 8 characters";
        }

        if (!RegExp(r'[A-Za-z]').hasMatch(value)) {
          return "Include at least one English letter";
        }

        if (!RegExp(r'\d').hasMatch(value)) {
          return "Include at least one number";
        }

        if (!passRegex.hasMatch(value)) {
          return "Use English letters and numbers only";
        }

        return null;
      },
      decoration: InputDecoration(
        hintText: "********",
        prefixIcon: Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          onPressed: () {
            setState(() {
              _isObscure = !_isObscure;
            });
          },
          icon: Icon(
            _isObscure
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
          ),
        ),
      ),
      obscureText: _isObscure,
      controller: widget.passwordController,
    );
  }
}
