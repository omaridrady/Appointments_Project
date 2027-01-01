import 'dart:async';
import 'package:http/http.dart' as http;

class ApiError implements Exception {
  final String message;

  const ApiError(this.message);

  factory ApiError.fromResponse(
    http.Response response, {
    String? conflictMessage,
  }) {
    // For 400 and 409 the API explains the reason in plain text, so show it.
    // ASP.NET's own validation errors are JSON, those aren't for the user.
    final body = response.body.trim();
    final hasReason = response.statusCode == 400 || response.statusCode == 409;
    if (hasReason && body.isNotEmpty && !body.startsWith('{')) {
      return ApiError(body);
    }

    return ApiError(switch (response.statusCode) {
      400 => "Check the details and try again.",
      401 => "Please sign in again.",
      403 => "You do not have permission.",
      404 => "The requested information was not found.",
      409 => conflictMessage ?? "Refresh and try again.",
      429 => "Too many requests. Try again shortly.",
      _ => "Something went wrong. Try again.",
    });
  }

  static String messageFor(Object error) {
    if (error is ApiError) return error.message;

    if (error is TimeoutException) {
      return "Request timed out. Refresh and check again.";
    }

    if (error is http.ClientException) {
      return "Could not connect to the server. Try again.";
    }

    return "Something went wrong. Try again.";
  }

  @override
  String toString() => message;
}
