import 'package:flutter/material.dart';
import 'package:tew/core/theme/app_theme.dart';

class FilterDialog extends StatelessWidget {
  final String title;
  final List<FilterOption> options;

  const FilterDialog({
    super.key,
    required this.title,
    required this.options,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      contentPadding: const EdgeInsets.symmetric(vertical: 10),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: options.map((opt) => ListTile(
          leading: Icon(opt.icon, color: AppTheme.textBody),
          title: Text(opt.label),
          onTap: () {
            Navigator.pop(context);
            opt.onTap();
          },
        )).toList(),
      ),
    );
  }
}

class FilterOption {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  FilterOption({required this.label, required this.icon, required this.onTap});
}
