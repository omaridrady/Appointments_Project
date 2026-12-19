import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class GpaTextField extends StatelessWidget {
  final TextEditingController gpaController;
  const GpaTextField({super.key, required this.gpaController});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: gpaController,
      keyboardType: TextInputType.numberWithOptions(decimal: true),
      // Digits and one decimal point, at most 2 decimals (e.g. 3.75)
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
      ],
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return "GPA is required";
        }
        final gpa = double.tryParse(value.trim());
        if (gpa == null) return "Enter a valid GPA";
        if (gpa < 0 || gpa > 4) return "GPA must be between 0 and 4";
        return null;
      },
      decoration: InputDecoration(
        hintText: "e.g. 3.50",
        prefixIcon: Icon(Icons.grade_outlined),
      ),
    );
  }
}
