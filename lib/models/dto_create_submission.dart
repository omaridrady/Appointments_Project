import 'dart:typed_data';

class SubmissionAttachment {
  final String fileName;
  final Uint8List bytes;

  const SubmissionAttachment({required this.fileName, required this.bytes});

  int get size => bytes.length;

  static const maxSize = 20 * 1024 * 1024; // for one file
  static const maxTotalSize = 100 * 1024 * 1024; // for all the files together

  // The same types as the API (SubmissionService.cs)
  static const allowedExtensions = [
    "pdf",
    "docx",
    "pptx",
    "jpg",
    "jpeg",
    "png",
  ];

  /// Why the file can't be sent, or null if it can.
  String? get validationError {
    final extension = fileName.split(".").last.toLowerCase();

    if (!fileName.contains(".") || !allowedExtensions.contains(extension)) {
      return "Unsupported file type: $fileName";
    }
    if (size > maxSize) return "$fileName exceeds the 20 MB limit";
    return null;
  }
}

class DtoCreateSubmission {
  final String? description;
  final List<SubmissionAttachment> files;

  const DtoCreateSubmission({this.description, required this.files});
}
