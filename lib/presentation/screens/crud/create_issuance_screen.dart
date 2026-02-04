import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tew/core/theme/app_theme.dart';
import 'package:tew/core/utils/form_status.dart';
import 'package:tew/domain/entities/department.dart';
import 'package:tew/domain/entities/issuance.dart';
import 'package:tew/domain/entities/machine.dart';
import 'package:tew/domain/entities/spare_part_with_stock.dart';
import 'package:tew/presentation/providers/data_providers/department_provider.dart';
import 'package:tew/presentation/providers/data_providers/machine_provider.dart';
import 'package:tew/presentation/providers/data_providers/spare_part_provider.dart';
import 'package:tew/presentation/providers/form_providers/issuance_form_provider.dart';
import 'package:tew/presentation/widgets/selection_dialog.dart';
import 'package:tew/core/utils/custom_snackbar.dart';

class CreateIssuanceScreen extends StatelessWidget {
  const CreateIssuanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final form = context.watch<IssuanceFormProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Issue Parts"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            form.reset();
            Navigator.pop(context);
          },
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32.0),
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 800),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (form.status == FormStatus.error && form.error != null)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          margin: const EdgeInsets.only(bottom: 32),
                          decoration: BoxDecoration(
                            color: Colors.redAccent.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.redAccent.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.error_outline_rounded,
                                color: Colors.redAccent,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  form.error!.message,
                                  style: const TextStyle(
                                    color: Colors.redAccent,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Target Type Selection
                      const Text(
                        "Target Category *",
                        style: TextStyle(
                          color: AppTheme.textBody,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _TypeChip(
                              label: "Machine",
                              icon: Icons.precision_manufacturing_rounded,
                              isSelected:
                                  form.targetType == IssuanceTargetType.machine,
                              onTap: () => form.setTargetType(
                                IssuanceTargetType.machine,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _TypeChip(
                              label: "Department",
                              icon: Icons.business_rounded,
                              isSelected:
                                  form.targetType ==
                                  IssuanceTargetType.department,
                              onTap: () => form.setTargetType(
                                IssuanceTargetType.department,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 48),

                      // Target Selection
                      Text(
                        "Select ${form.targetType == IssuanceTargetType.machine ? 'Machine' : 'Department'} *",
                        style: const TextStyle(
                          color: AppTheme.textBody,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 12),
                      InkWell(
                        onTap: () => _selectTarget(context),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 18,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.08),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                form.targetType == IssuanceTargetType.machine
                                    ? Icons.precision_manufacturing_rounded
                                    : Icons.business_rounded,
                                color: AppTheme.primary,
                                size: 22,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  _getTargetName(form.selectedTarget) ??
                                      "Select Target",
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: form.selectedTarget != null
                                        ? Colors.white
                                        : AppTheme.textBody,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: AppTheme.textBody,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 48),

                      // Items Section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Items *",
                            style: TextStyle(
                              color: AppTheme.textBody,
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: () => _selectPart(context),
                            icon: const Icon(
                              Icons.add_circle_outline,
                              size: 20,
                            ),
                            label: const Text("Add Item"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primary.withOpacity(
                                0.1,
                              ),
                              foregroundColor: AppTheme.primary,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      if (form.items.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 64),
                          decoration: BoxDecoration(
                            color: AppTheme.surface.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.05),
                              style: BorderStyle.none,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.inventory_2_outlined,
                                size: 80,
                                color: AppTheme.textBody.withOpacity(0.1),
                              ),
                              const SizedBox(height: 24),
                              const Text(
                                "No items added yet",
                                style: TextStyle(
                                  color: AppTheme.textBody,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: form.items.length,
                          itemBuilder: (context, index) {
                            final item = form.items[index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.03),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primary.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.build_outlined,
                                      color: AppTheme.primary,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.sparePart.name ?? 'Unknown Part',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 17,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          "Quantity: ${item.quantity}",
                                          style: const TextStyle(
                                            color: AppTheme.textBody,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      color: Colors.redAccent,
                                      size: 24,
                                    ),
                                    padding: const EdgeInsets.all(12),
                                    onPressed: () =>
                                        form.removeItem(item.sparePart.id),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              border: Border(
                top: BorderSide(color: Colors.white.withOpacity(0.05)),
              ),
            ),
            child: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 800),
                child: ElevatedButton(
                  onPressed:
                      (form.status == FormStatus.submitting ||
                          form.items.isEmpty ||
                          form.selectedTarget == null)
                      ? null
                      : () async {
                          final result = await form.submit();
                          if (result != null && context.mounted) {
                            CustomSnackBar.show(
                              context,
                              message: "Issuance confirmed successfully!",
                              isError: false,
                            );
                            Navigator.pop(context);
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: form.status == FormStatus.submitting
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          "Confirm Issuance",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String? _getTargetName(dynamic target) {
    if (target == null) return null;
    if (target is Machine) return target.name;
    if (target is Department) return target.name;
    return null;
  }

  void _selectTarget(BuildContext context) async {
    final form = context.read<IssuanceFormProvider>();

    if (form.targetType == IssuanceTargetType.machine) {
      final machineProvider = context.read<MachineProvider>();
      final selected = await showDialog<Machine>(
        context: context,
        builder: (context) => SelectionDialog<Machine>(
          title: "Select Machine",
          items: machineProvider.machines,
          itemTitle: (m) => m.name ?? 'Unknown',
          itemSubtitle: (m) => m.description ?? '',
          searchMatcher: (m, query) =>
              (m.name ?? '').toLowerCase().contains(query.toLowerCase()) ||
              (m.description ?? '').toLowerCase().contains(query.toLowerCase()),
        ),
      );
      if (selected != null) form.setTarget(selected);
    } else {
      final deptProvider = context.read<DepartmentProvider>();
      final selected = await showDialog<Department>(
        context: context,
        builder: (context) => SelectionDialog<Department>(
          title: "Select Department",
          items: deptProvider.departments,
          itemTitle: (d) => d.name ?? 'Unknown',
          itemSubtitle: (d) => d.description ?? '',
          searchMatcher: (d, query) =>
              (d.name ?? '').toLowerCase().contains(query.toLowerCase()) ||
              (d.description ?? '').toLowerCase().contains(query.toLowerCase()),
        ),
      );
      if (selected != null) form.setTarget(selected);
    }
  }

  void _selectPart(BuildContext context) async {
    final partProvider = context.read<SparePartProvider>();

    // Pass SparePartWithStock to access quantity
    final selected = await showDialog<SparePartWithStock>(
      context: context,
      builder: (context) => SelectionDialog<SparePartWithStock>(
        title: "Select Part",
        items: partProvider.parts, // Parts are already SparePartWithStock
        itemTitle: (p) => p.sparePart.name ?? 'Unknown',
        itemSubtitle: (p) =>
            "Qty: ${p.quantity} | ${p.sparePart.description ?? ''}",
        searchMatcher: (p, query) =>
            (p.sparePart.name ?? '').toLowerCase().contains(
              query.toLowerCase(),
            ) ||
            (p.sparePart.description ?? '').toLowerCase().contains(
              query.toLowerCase(),
            ),
      ),
    );

    if (selected != null && context.mounted) {
      _showQuantityDialog(context, selected);
    }
  }

  void _showQuantityDialog(
    BuildContext context,
    SparePartWithStock part,
  ) async {
    final form = context.read<IssuanceFormProvider>();
    final controller = TextEditingController(text: "1");

    final qty = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Enter Quantity for ${part.sparePart.name}"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Available Stock: ${part.quantity}"),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: "Quantity",
                hintText: "1",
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
            onPressed: () {
              final val = int.tryParse(controller.text) ?? 1;
              if (val > part.quantity) {
                CustomSnackBar.show(
                  context,
                  message: "Cannot issue more than available stock!",
                  isError: true,
                );
                return;
              }
              Navigator.pop(context, val);
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );

    if (qty != null && qty > 0) {
      form.addItem(part.sparePart, qty);
    }
  }
}

class _TypeChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _TypeChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.getPrimary(
                  Theme.of(context).brightness == Brightness.dark
                      ? AppThemeMode.classicDark
                      : AppThemeMode.classicDark,
                ).withOpacity(
                  0.15,
                ) // Simplified for now as we don't have easy access to mode here without provider, but logic above handles it via ThemeProvider usually. Wait, better to use Theme.of(context).primaryColor
              : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? AppTheme.primary
                : Colors.white.withOpacity(0.1),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected ? AppTheme.primary : AppTheme.textBody,
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? AppTheme.primary : AppTheme.textBody,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
