import 'package:flutter/material.dart';

void showAuthError(BuildContext context, String code) {
  String message;

  switch (code) {
    case "email-already-in-use":
      message = "This email is already registered.";
      break;

    case "invalid-email":
      message = "Please enter a valid email address.";
      break;

    case "invalid-credential":
    case "wrong-password":
    case "user-not-found":
      message = "Incorrect email or password.";
      break;

    case "weak-password":
      message = "Please choose a stronger password.";
      break;

    case "user-disabled":
      message = "Your account has been disabled.";
      break;

    case "network-request-failed":
      message = "Please check your internet connection.";
      break;

    case "too-many-requests":
      message = "Too many attempts. Please try again later.";
      break;

    case "operation-not-allowed":
      message = "Email and password authentication is disabled.";
      break;

    default:
      message = "Authentication failed. Please try again.";
  }

  ScaffoldMessenger.of(context).hideCurrentSnackBar();

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.white),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),

      backgroundColor: Colors.red.shade700,
      behavior: SnackBarBehavior.floating,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),

      duration: const Duration(seconds: 3),
    ),
  );
}
