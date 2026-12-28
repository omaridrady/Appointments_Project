import 'dart:typed_data';

class SubmissionAttachment {
  final String fileName;
  final int size;
  final String? path;
  final Uint8List? bytes;

  const SubmissionAttachment({
    required this.fileName,
    required this.size,
    this.path,
    this.bytes,
  });

  static const maxSize = 20 * 1024 * 1024;

  static const allowedExtensions = [
    "pdf",
    "docx",
    "pptx",
    "jpg",
    "jpeg",
    "png",
    "webp",
    "gif",
    "bmp",
    "heic",
    "heif",
  ];

  String get extension => fileName.split(".").last.toLowerCase();

  String? get validationError {
    if (!fileName.contains(".") || !allowedExtensions.contains(extension)) {
      return "Unsupported file type: $fileName";
    }

    if (size < 0 || size > maxSize) {
      return "File exceeds the 20 MB limit: $fileName";
    }

    if (bytes == null && (path == null || path!.isEmpty)) {
      return "Unable to read file: $fileName";
    }

    return null;
  }
}

class DtoCreateSubmission {
  final String? description;
  final List<SubmissionAttachment> files;

  const DtoCreateSubmission({this.description, required this.files});

  String? get validationError {
    if (files.isEmpty) {
      return "Attach at least one file";
    }

    for (final file in files) {
      final error = file.validationError;

      if (error != null) return error;
    }

    return null;
  }
}
