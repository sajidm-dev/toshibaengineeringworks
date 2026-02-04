import 'package:flutter/material.dart';
import 'package:tew/core/theme/app_theme.dart';

enum OverlayType { success, error, info }

class StatusOverlay extends StatelessWidget {
  final String message;
  final OverlayType type;
  final bool isLoading;
  final VoidCallback onDismiss;

  const StatusOverlay({
    super.key,
    required this.message,
    required this.type,
    this.isLoading = false,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    Color color;
    IconData icon;

    switch (type) {
      case OverlayType.success:
        color = Colors.greenAccent;
        icon = Icons.check_circle_rounded;
        break;
      case OverlayType.error:
        color = Colors.redAccent;
        icon = Icons.error_rounded;
        break;
      case OverlayType.info:
        color = AppTheme.primary;
        icon = Icons.info_rounded;
        break;
    }

    return Container(
      width: 320,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.surface.withOpacity(0.95),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          if (isLoading)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppTheme.primary,
              ),
            )
          else
            Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          IconButton(
            onPressed: onDismiss,
            icon: const Icon(Icons.close_rounded, size: 18),
            color: Colors.white.withOpacity(0.5),
            padding: EdgeInsets.zero,
            alignment: Alignment.centerRight,
          ),
        ],
      ),
    );
  }
}
