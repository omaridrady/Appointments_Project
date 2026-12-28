import 'package:http/http.dart' as http;

import 'package:appointments_projects_app/models/dto_create_submission.dart';

abstract final class SubmissionMultipart {
  static Future<void> addToRequest(
    http.MultipartRequest request,
    DtoCreateSubmission submission,
  ) async {
    final error = submission.validationError;

    if (error != null) {
      throw ArgumentError(error);
    }

    final files = <http.MultipartFile>[];

    for (final file in submission.files) {
      final bytes = file.bytes;

      final multipartFile = bytes != null
          ? http.MultipartFile.fromBytes(
              "files",
              bytes,
              filename: file.fileName,
            )
          : await http.MultipartFile.fromPath(
              "files",
              file.path!,
              filename: file.fileName,
            );

      if (multipartFile.length > SubmissionAttachment.maxSize) {
        throw ArgumentError("File exceeds the 20 MB limit: ${file.fileName}");
      }

      files.add(multipartFile);
    }

    final description = submission.description?.trim();

    if (description != null && description.isNotEmpty) {
      request.fields["description"] = description;
    }

    request.files.addAll(files);
  }
}
