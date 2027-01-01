import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

Future<int?> showRandomAssignmentDialog(
  BuildContext context, {
  required int minSize,
  required int maxSize,
}) {
  return showDialog<int>(
    context: context,
    builder: (_) => _RandomAssignmentForm(minSize: minSize, maxSize: maxSize),
  );
}

class _RandomAssignmentForm extends StatefulWidget {
  final int minSize;
  final int maxSize;

  const _RandomAssignmentForm({required this.minSize, required this.maxSize});

  @override
  State<_RandomAssignmentForm> createState() => _RandomAssignmentFormState();
}

class _RandomAssignmentFormState extends State<_RandomAssignmentForm> {
  int? teamSize;

  @override
  void initState() {
    super.initState();
    teamSize = widget.minSize;
  }

  bool get isValid =>
      teamSize != null &&
      teamSize! >= widget.minSize &&
      teamSize! <= widget.maxSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AlertDialog(
      scrollable: true,
      backgroundColor: colors.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      title: Text(
        "Assign students",
        style: theme.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      content: SizedBox(
        width: 390,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              "Existing teams stay unchanged.",
              style: theme.textTheme.bodySmall,
            ),

            const SizedBox(height: 16),

            Text("Preferred team size", style: theme.textTheme.titleSmall),

            const SizedBox(height: 8),

            TextFormField(
              initialValue: widget.minSize.toString(),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                helperText: "Allowed size: ${widget.minSize}–${widget.maxSize}",
                errorText: isValid ? null : "Enter a valid team size",
              ),
              onChanged: (value) {
                setState(() => teamSize = int.tryParse(value));
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text("Cancel"),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: isValid ? () => Navigator.of(context).pop(teamSize) : null,
          child: Text("Assign"),
        ),
      ],
    );
  }
}
