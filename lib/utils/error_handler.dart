import 'package:flutter/material.dart';

class ErrorHandler {
  static void showAuthErrorDialog(BuildContext context, Object e) {
    String errorMessage;
    if (e.toString().contains('weak-password')) {
      errorMessage = 'The password provided is too weak.';
    } else if (e.toString().contains('email-already-in-use')) {
      errorMessage = 'An account already exists for that email.';
    } else if (e.toString().contains('invalid-email')) {
      errorMessage = 'The email address is not valid.';
    } else if (e.toString().contains('user-not-found')) {
      errorMessage = 'No user found for that email.';
    } else if (e.toString().contains('wrong-password')) {
      errorMessage = 'Wrong password provided for that user.';
    } else {
      errorMessage = 'An unknown error occurred. Please try again.';
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.error_outline, color: Theme.of(context).colorScheme.error),
            const SizedBox(width: 10),
            const Text('Authentication Error'),
          ],
        ),
        content: Text(errorMessage),
        actions: <Widget>[
          TextButton(
            child: const Text('Okay'),
            onPressed: () {
              Navigator.of(ctx).pop();
            },
          )
        ],
      ),
    );
  }
}