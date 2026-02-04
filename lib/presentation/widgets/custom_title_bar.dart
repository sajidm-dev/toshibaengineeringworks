import 'package:bitsdojo_window/bitsdojo_window.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tew/core/theme/app_theme.dart';
import 'package:tew/presentation/providers/theme_provider.dart';

class CustomTitleBar extends StatelessWidget {
  const CustomTitleBar({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final surfaceColor = AppTheme.getSurface(themeProvider.mode);

    return WindowTitleBarBox(
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Material(
          color: surfaceColor,
          child: Row(
            children: [
              const SizedBox(width: 16),
              // Using standard icon for now, ensuring it's white and larger
              Image.asset(
                'assets/app_icon.png',
                width: 16,
                height: 16,
                color: Colors.white,
              ),
              const SizedBox(width: 12),
              const Text(
                "Toshiba Engineering Works",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Expanded(child: MoveWindow()),
              const WindowButtons(),
            ],
          ),
        ),
      ),
    );
  }
}

class WindowButtons extends StatelessWidget {
  const WindowButtons({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final primary = AppTheme.getPrimary(themeProvider.mode);

    final colors = WindowButtonColors(
      iconNormal: Colors.grey[400],
      mouseOver: primary.withOpacity(0.2),
      mouseDown: primary.withOpacity(0.4),
      iconMouseOver: primary,
      iconMouseDown: primary,
    );

    final closeColors = WindowButtonColors(
      mouseOver: const Color(0xFFD32F2F),
      mouseDown: const Color(0xFFB71C1C),
      iconNormal: Colors.grey[400],
      iconMouseOver: Colors.white,
    );

    return Row(
      children: [
        MinimizeWindowButton(colors: colors),
        MaximizeWindowButton(colors: colors),
        CloseWindowButton(colors: closeColors),
      ],
    );
  }
}
