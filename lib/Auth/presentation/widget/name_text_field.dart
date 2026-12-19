import 'package:flutter/material.dart';

class NameTextField extends StatelessWidget {
  final TextEditingController nameController;
  const NameTextField({super.key, required this.nameController});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Full name is required";
        }
        return null;
      },
      decoration: InputDecoration(
        hintText: "Enter your name",
        prefixIcon: Icon(Icons.person_outline),
      ),
      controller: nameController,
    );
  }
}
