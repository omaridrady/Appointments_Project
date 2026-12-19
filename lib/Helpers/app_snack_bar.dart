import 'package:flutter/material.dart';

abstract final class AppSnackBar {
  static void success(BuildContext context, String message) => _show(
    context,
    message,
    Icons.check_circle_outline,
    const Color(0xFFE2F5EA),
    const Color(0xFF17683F),
  );

  static void error(BuildContext context, String message) => _show(
    context,
    message,
    Icons.error_outline,
    const Color(0xFFFDE7E7),
    const Color(0xFFAE3030),
  );

  static void warning(BuildContext context, String message) => _show(
    context,
    message,
    Icons.warning_amber_rounded,
    const Color(0xFFFFF1D5),
    const Color(0xFF825200),
  );

  static void info(BuildContext context, String message) => _show(
    context,
    message,
    Icons.info_outline,
    const Color(0xFFE3ECFC),
    const Color(0xFF28559A),
  );

  static void _show(
    BuildContext context,
    String message,
    IconData icon,
    Color background,
    Color foreground,
  ) {
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(12),
          backgroundColor: background,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          showCloseIcon: false,
          duration: const Duration(milliseconds: 1500),
          content: Row(
            children: [
              Icon(icon, color: foreground),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }
}
