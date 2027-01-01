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
    final editing = widget.existingComment?.trim().isNotEmpty ?? false;

    return AlertDialog(
      scrollable: true,
      backgroundColor: theme.colorScheme.surfaceContainer,
      surfaceTintColor: Colors.transparent,

      title: Text(
        editing ? "Edit comment" : "Add comment",
        style: theme.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),

      content: SizedBox(
        width: 390,
        child: TextFormField(
          initialValue: comment,
          minLines: 3,
          maxLines: 6,
          maxLength: 1000,
          decoration: const InputDecoration(
            labelText: "Feedback",
            alignLabelWithHint: true,
            border: OutlineInputBorder(),
          ),
          onChanged: (value) {
            setState(() => comment = value);
          },
        ),
      ),

      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text("Cancel"),
        ),

        FilledButton(
          onPressed: comment.trim().isEmpty
              ? null
              : () => Navigator.of(context).pop(comment.trim()),
          child: Text(editing ? "Save" : "Send"),
        ),
      ],
    );
  }
}
