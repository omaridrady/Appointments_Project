import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import 'package:appointments_projects_app/models/dto_create_submission.dart';

Future<DtoCreateSubmission?> showSubmissionDialog(
  BuildContext context, {
  required String phaseName,
}) {
  return showDialog<DtoCreateSubmission>(
    context: context,
    builder: (_) => _SubmissionForm(phaseName: phaseName),
  );
}

class _SubmissionForm extends StatefulWidget {
  final String phaseName;

  const _SubmissionForm({required this.phaseName});

  @override
  State<_SubmissionForm> createState() => _SubmissionFormState();
}

class _SubmissionFormState extends State<_SubmissionForm> {
  String description = "";
  final files = <SubmissionAttachment>[];

  bool picking = false;
  String? errorMessage;

  Future<void> _pickFiles() async {
    if (picking) return;

    setState(() {
      picking = true;
      errorMessage = null;
    });

    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: SubmissionAttachment.allowedExtensions,
      );

      if (!mounted || result.isEmpty) return;

      final selected = <SubmissionAttachment>[];
      final errors = <String>[];

      for (final file in result) {
        final size = await file.length();

        if (!mounted) return;

        if (size == null || size < 0) {
          errors.add("Unable to read ${file.name}");
          continue;
        }

        if (size > SubmissionAttachment.maxSize) {
          errors.add("${file.name} exceeds the 20 MB limit");
          continue;
        }

        final bytes = await file.readAsBytes();

        if (!mounted) return;

        final attachment = SubmissionAttachment(
          fileName: file.name,
          size: bytes.length,
          path: kIsWeb ? null : file.path,
          bytes: bytes,
        );

        final error = attachment.validationError;

        if (error != null) {
          errors.add(error);
          continue;
        }

        final duplicate = [...files, ...selected].any(
          (item) =>
              item.fileName == attachment.fileName &&
              item.size == attachment.size &&
              item.path == attachment.path,
        );

        if (!duplicate) {
          selected.add(attachment);
        }
      }

      setState(() {
        files.addAll(selected);

        errorMessage = errors.isEmpty ? null : errors.join("\n");
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        errorMessage = "Unable to select files. Please try again.";
      });
    } finally {
      if (mounted) {
        setState(() => picking = false);
      }
    }
  }

  String _fileSize(int bytes) {
    if (bytes >= 1024 * 1024) {
      return "${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB";
    }

    return "${(bytes / 1024).toStringAsFixed(1)} KB";
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AlertDialog(
      scrollable: true,
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,

      title: Text("Submit phase", style: theme.textTheme.titleLarge),

      content: SizedBox(
        width: 390,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.phaseName, style: theme.textTheme.titleMedium),

            const SizedBox(height: 16),

            Text("Description (optional)", style: theme.textTheme.titleSmall),

            const SizedBox(height: 6),

            TextField(
              minLines: 2,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: "Add submission details...",
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => description = value,
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: Text("Attachments", style: theme.textTheme.titleSmall),
                ),

                TextButton.icon(
                  onPressed: picking ? null : _pickFiles,
                  icon: const Icon(Icons.attach_file),
                  label: const Text("Add files"),
                ),
              ],
            ),

            if (picking) const LinearProgressIndicator(),

            for (int i = 0; i < files.length; i++)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.insert_drive_file_outlined),
                title: Text(files[i].fileName),
                subtitle: Text(_fileSize(files[i].size)),
                trailing: IconButton(
                  tooltip: "Remove file",
                  onPressed: picking
                      ? null
                      : () {
                          setState(() {
                            files.removeAt(i);
                            errorMessage = null;
                          });
                        },
                  icon: const Icon(Icons.close),
                ),
              ),

            Text(
              "PDF, DOCX, PPTX and supported images. "
              "Up to 20 MB per file.",
              style: theme.textTheme.bodySmall,
            ),

            if (errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(errorMessage!, style: TextStyle(color: colors.error)),
            ],
          ],
        ),
      ),

      actions: [
        OutlinedButton(
          onPressed: picking ? null : () => Navigator.of(context).pop(),
          child: const Text("Cancel"),
        ),

        FilledButton(
          onPressed: picking || files.isEmpty
              ? null
              : () {
                  final note = description.trim();

                  Navigator.of(context).pop(
                    DtoCreateSubmission(
                      description: note.isEmpty ? null : note,
                      files: List.unmodifiable(files),
                    ),
                  );
                },
          child: const Text("Submit"),
        ),
      ],
    );
  }
}
