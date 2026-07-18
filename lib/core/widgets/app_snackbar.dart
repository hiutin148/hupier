import 'package:flutter/material.dart';

/// Helper tĩnh để show SnackBar đồng nhất trong toàn app,
/// tránh việc mỗi màn hình tự viết `ScaffoldMessenger.of(context)...`
/// với style khác nhau.
class AppSnackBar {
  AppSnackBar._();

  static void success(BuildContext context, String message) {
    _show(context, message, icon: Icons.check_circle, color: Colors.green);
  }

  static void error(BuildContext context, String message) {
    _show(context, message, icon: Icons.error, color: Colors.red);
  }

  static void info(BuildContext context, String message) {
    _show(context, message, icon: Icons.info, color: Colors.blueGrey);
  }

  static void _show(
      BuildContext context,
      String message, {
        required IconData icon,
        required Color color,
      }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        content: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(message, style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}