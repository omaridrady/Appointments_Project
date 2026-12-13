import 'package:appointments_projects_app/models/user_type.dart';
import 'package:flutter/material.dart';

class EducationLevelDropList extends StatelessWidget {
  final enEducationalLevel? value;
  Function (enEducationalLevel?) onChanged;
  final List<enEducationalLevel> levels;

   EducationLevelDropList({
    super.key,
    required this.value,
    required this.onChanged,
    this.levels = enEducationalLevel.values,
  });



  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return DropdownButtonFormField<enEducationalLevel>(
      initialValue: value,
      hint: Text(
        "Select your education",
        style: text.bodyMedium?.copyWith(color: color.onSurfaceVariant),
      ),
      items: levels
          .map(
            (level) => DropdownMenuItem(
              value: level,
              child: Text(level.name, style: text.bodyMedium),
            ),
          )
          .toList(),
      onChanged: onChanged,
      validator: (value) =>
          value == null ? "Education level is required" : null,
      dropdownColor: color.surfaceContainer,
      iconEnabledColor: color.onSurfaceVariant,
      borderRadius: BorderRadius.circular(16),
      // Borders and fill come from inputDecorationTheme in app_theme.dart
      decoration: InputDecoration(prefixIcon: Icon(Icons.school_outlined)),
    );
  }
}
