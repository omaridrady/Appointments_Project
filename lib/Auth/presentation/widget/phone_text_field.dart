import 'package:flutter/material.dart';

class PhoneTextField extends StatelessWidget {
  final TextEditingController phoneController;
  PhoneTextField({super.key, required this.phoneController});
  final RegExp phoneReg = RegExp(r'^(07\d{8}|\+962\d{9})$');
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Phone number is required";
        }
        if (!phoneReg.hasMatch(value.trim()))
          return "Enter a valid phone number";

        return null;
      },
      keyboardType: TextInputType.phone,
      decoration: InputDecoration(
        hintText: "07XXXXXXXX",
        prefixIcon: Icon(Icons.phone_outlined),
      ),
      controller: phoneController,
    );
  }
}
