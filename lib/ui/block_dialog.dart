import 'dart:async';

import 'package:flutter/material.dart';

Future<void> showLoginBlockedDialog(
  BuildContext context, {
  required String message,
  required String correlationId,
  double? expiresInSeconds, // from res['expires_in']
}) async {
  final initial = expiresInSeconds?.ceil();
  int remaining = (initial != null && initial > 0) ? initial : 0;

  Timer? timer;

  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setState) {
          timer ??= Timer.periodic(const Duration(seconds: 1), (_) {
            if (remaining <= 0) {
              timer?.cancel();
              timer = null;
              return;
            }
            setState(() => remaining -= 1);
          });

          return AlertDialog(
            title: const Text('Login Blocked'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(message),
                const SizedBox(height: 12),
                if (initial != null && initial > 0)
                  Text('Try again in $remaining seconds.'),
                const SizedBox(height: 12),
                Text(
                  'Correlation ID: $correlationId',
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  timer?.cancel();
                  timer = null;
                  Navigator.of(ctx).pop();
                },
                child: const Text('OK'),
              ),
            ],
          );
        },
      );
    },
  );
}
