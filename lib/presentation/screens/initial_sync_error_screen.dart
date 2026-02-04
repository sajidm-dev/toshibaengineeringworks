import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

class InitialSyncErrorScreen extends StatelessWidget {
  final String? errorMessage;
  final Future<void> Function() onRetry;
  const InitialSyncErrorScreen({
    super.key,
    required this.errorMessage,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Color(0xFFFF5252)),
          const SizedBox(height: 16),
          Text(
            errorMessage ??
                "An unknown error occurred during initial synchronization.",
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () async {
              await onRetry();
            },
            child: const Text("Retry"),
          ),
        ],
      ),
    );
  }
}
