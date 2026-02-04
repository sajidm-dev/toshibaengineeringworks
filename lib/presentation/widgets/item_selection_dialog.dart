import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tew/domain/entities/spare_part.dart';
import 'package:tew/presentation/providers/data_providers/spare_part_provider.dart';
import 'package:tew/core/theme/app_theme.dart';

class ItemSelectionDialog extends StatefulWidget {
  final Function(SparePart, int) onAdd;

  const ItemSelectionDialog({super.key, required this.onAdd});

  @override
  State<ItemSelectionDialog> createState() => _ItemSelectionDialogState();
}

class _ItemSelectionDialogState extends State<ItemSelectionDialog> {
  SparePart? _selectedPart;
  final TextEditingController _quantityController = TextEditingController(
    text: "1",
  );

  @override
  Widget build(BuildContext context) {
    final parts = context.watch<SparePartProvider>().parts;

    return AlertDialog(
      title: const Text("Add Item"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Part Selection Dropdown
          DropdownButtonFormField<SparePart>(
            initialValue: _selectedPart,
            decoration: const InputDecoration(
              labelText: "Part *",
              prefixIcon: Icon(Icons.build_rounded, size: 20),
            ),
            items: parts
                .map(
                  (p) => DropdownMenuItem(
                    value: p.sparePart,
                    child: Text(p.sparePart.name ?? p.sparePart.id),
                  ),
                )
                .toList(),
            onChanged: (v) => setState(() => _selectedPart = v),
          ),
          const SizedBox(height: 20),
          // Quantity Field
          TextField(
            controller: _quantityController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "Quantity *",
              prefixIcon: Icon(Icons.numbers_rounded, size: 20),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: _selectedPart == null
              ? null
              : () {
                  final qty = int.tryParse(_quantityController.text) ?? 1;
                  widget.onAdd(_selectedPart!, qty);
                  Navigator.pop(context);
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primary,
            foregroundColor: Colors.white,
          ),
          child: const Text("Add"),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }
}
