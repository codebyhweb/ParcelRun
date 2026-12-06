import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum MessageType { success, error, info, warning }

class MessageService {
  static void show(
    BuildContext context,
    String message, {
    MessageType type = MessageType.info,
  }) {
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    // Icon and colors based on type
    IconData icon;
    Color color;
    Color iconColor;

    switch (type) {
      case MessageType.success:
        icon = Icons.check_circle_rounded;
        color = const Color(0xFFE8F5E9);
        iconColor = const Color(0xFF2E7D32);
        break;
      case MessageType.error:
        icon = Icons.error_rounded;
        color = const Color(0xFFFFEBEE);
        iconColor = const Color(0xFFC62828);
        break;
      case MessageType.warning:
        icon = Icons.warning_rounded;
        color = const Color(0xFFFFF3E0);
        iconColor = const Color(0xFFEF6C00);
        break;
      case MessageType.info:
        icon = Icons.info_rounded;
        color = const Color(0xFFE3F2FD);
        iconColor = const Color(0xFF1565C0);
        break;
    }

    scaffoldMessenger.showSnackBar(
      SnackBar(
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        duration: const Duration(seconds: 4),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        content: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(20),
                blurRadius: 15,
                spreadRadius: 2,
                offset: const Offset(0, 5),
              ),
            ],
            border: Border.all(color: color, width: 2),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Text(
                  message,
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.black87,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => scaffoldMessenger.hideCurrentSnackBar(),
                icon: const Icon(Icons.close, color: Colors.grey, size: 18),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Shorthands
  static void success(BuildContext context, String message) =>
      show(context, message, type: MessageType.success);
  static void error(BuildContext context, String message) =>
      show(context, message, type: MessageType.error);
  static void warning(BuildContext context, String message) =>
      show(context, message, type: MessageType.warning);
  static void info(BuildContext context, String message) =>
      show(context, message, type: MessageType.info);
}
