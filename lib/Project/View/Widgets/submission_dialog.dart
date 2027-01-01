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
              item.size == attachment.size,
        );

        if (duplicate) continue;

        // The API refuses a request bigger than this.
        final total = [
          ...files,
          ...selected,
          attachment,
        ].fold(0, (sum, item) => sum + item.size);
        if (total > SubmissionAttachment.maxTotalSize) {
          errors.add("All the files together can't exceed 100 MB");
          break;
        }

        selected.add(attachment);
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
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      backgroundColor: colors.surfaceContainer,
      surfaceTintColor: Colors.transparent,

      title: Text(
        "Submit phase",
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
              widget.phaseName,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 16),

            Text("Description (optional)", style: theme.textTheme.titleSmall),

            const SizedBox(height: 6),

            TextField(
              minLines: 2,
              maxLines: 5,
              maxLength: 2000,
              decoration: const InputDecoration(
                hintText: "Add submission details...",
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => description = value,
            ),

            const SizedBox(height: 12),

            Text("Attachments", style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: picking ? null : _pickFiles,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 12,
                ),
                side: BorderSide(
                  color: picking ? colors.outlineVariant : colors.primary,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_upload_outlined, size: 28),
                  const SizedBox(height: 6),
                  const Text("Add files"),
                  const SizedBox(height: 4),
                  Text(
                    "Up to 20 MB per file",
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            if (picking) const LinearProgressIndicator(),

            for (int i = 0; i < files.length; i++)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                tileColor: colors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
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
              "PDF, DOCX, PPTX, JPG and PNG.",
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
        TextButton(
          onPressed: picking ? null : () => Navigator.of(context).pop(),
          child: const Text("Cancel"),
        ),

        FilledButton(
          style: FilledButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: picking || files.isEmpty
              ? null
              : () {
                  final text = description.trim();

                  Navigator.of(context).pop(
                    DtoCreateSubmission(
                      description: text.isEmpty ? null : text,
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
