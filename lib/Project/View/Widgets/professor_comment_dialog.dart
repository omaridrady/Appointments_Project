import 'package:flutter/material.dart';

Future<String?> showProfessorCommentDialog(
  BuildContext context, {
  String? existingComment,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _CommentForm(existingComment: existingComment),
  );
}

class _CommentForm extends StatefulWidget {
  final String? existingComment;

  const _CommentForm({this.existingComment});

  @override
  State<_CommentForm> createState() => _CommentFormState();
}

class _CommentFormState extends State<_CommentForm> {
  late String comment;

  @override
  void initState() {
    super.initState();
    comment = widget.existingComment ?? "";
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      scrollable: true,
      backgroundColor: theme.colorScheme.surface,
      surfaceTintColor: Colors.transparent,

      title: Text("Professor comment", style: theme.textTheme.titleLarge),

      content: SizedBox(
        width: 390,
        child: TextFormField(
          initialValue: comment,
          minLines: 3,
          maxLines: 6,
          decoration: const InputDecoration(
            hintText: "Write your feedback...",
            border: OutlineInputBorder(),
          ),
          onChanged: (value) {
            setState(() => comment = value);
          },
        ),
      ),

      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text("Cancel"),
        ),

        FilledButton(
          onPressed: comment.trim().isEmpty
              ? null
              : () => Navigator.of(context).pop(comment.trim()),
          child: const Text("Send"),
        ),
      ],
    );
  }
}
