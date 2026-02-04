import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tew/core/theme/app_theme.dart';
import 'package:tew/core/utils/form_status.dart';
import 'package:tew/domain/entities/spare_part.dart';
import 'package:tew/domain/entities/supplier.dart';
import 'package:tew/presentation/providers/data_providers/suppleir_provider.dart';
import 'package:tew/presentation/providers/data_providers/spare_part_provider.dart';
import 'package:tew/presentation/providers/form_providers/invoice_form_provider.dart';
import 'package:tew/presentation/widgets/selection_dialog.dart';
import 'package:tew/core/utils/custom_snackbar.dart';

class CreateInvoiceScreen extends StatelessWidget {
  const CreateInvoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final form = context.watch<InvoiceFormProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Create Invoice"),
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
                            border: Border.all(color: Colors.redAccent.withOpacity(0.3)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline_rounded, color: Colors.redAccent),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  form.error!.message,
                                  style: const TextStyle(color: Colors.redAccent),
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Supplier Selection
                      const Text(
                        "Supplier *",
                        style: TextStyle(
                          color: AppTheme.textBody,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 12),
                      InkWell(
                        onTap: () => _selectSupplier(context),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white.withOpacity(0.08)),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.business_rounded,
                                color: AppTheme.primary,
                                size: 22,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  form.selectedSupplier?.name ?? "Select Supplier",
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: form.selectedSupplier != null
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
                            icon: const Icon(Icons.add_circle_outline, size: 20),
                            label: const Text("Add Item"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primary.withOpacity(0.1),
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
                                border: Border.all(color: Colors.white.withOpacity(0.03)),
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
                                      crossAxisAlignment: CrossAxisAlignment.start,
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
                                    onPressed: () => form.removeItem(item.sparePart.id),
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
                  onPressed: (form.status == FormStatus.submitting ||
                          form.items.isEmpty ||
                          form.selectedSupplier == null)
                      ? null
                      : () async {
                          final result = await form.submit();
                          if (result != null && context.mounted) {
                            CustomSnackBar.show(
                              context,
                              message: "Invoice created successfully!",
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
                          "Create Invoice",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _selectSupplier(BuildContext context) async {
    final supplierProvider = context.read<SupplierProvider>();
    final form = context.read<InvoiceFormProvider>();

    final selected = await showDialog<Supplier>(
      context: context,
      builder: (context) => SelectionDialog<Supplier>(
        title: "Select Supplier",
        items: supplierProvider.suppliers,
        itemTitle: (s) => s.name ?? 'Unknown',
        itemSubtitle: (s) => s.contact ?? '',
        searchMatcher: (s, query) =>
            (s.name ?? '').toLowerCase().contains(query.toLowerCase()) ||
            (s.contact ?? '').toLowerCase().contains(query.toLowerCase()),
      ),
    );

    if (selected != null) {
      form.setSupplier(selected);
    }
  }

  void _selectPart(BuildContext context) async {
    final partProvider = context.read<SparePartProvider>();

    final selected = await showDialog<SparePart>(
      context: context,
      builder: (context) => SelectionDialog<SparePart>(
        title: "Select Part",
        items: partProvider.parts.map((p) => p.sparePart).toList(),
        itemTitle: (p) => p.name ?? 'Unknown',
        itemSubtitle: (p) => p.description ?? '',
        searchMatcher: (p, query) =>
            (p.name ?? '').toLowerCase().contains(query.toLowerCase()) ||
            (p.description ?? '').toLowerCase().contains(query.toLowerCase()),
      ),
    );

    if (selected != null && context.mounted) {
      _showQuantityDialog(context, selected);
    }
  }

  void _showQuantityDialog(BuildContext context, SparePart part) async {
    final form = context.read<InvoiceFormProvider>();
    final controller = TextEditingController(text: "1");

    final qty = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Enter Quantity for ${part.name}"),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: "Quantity",
            hintText: "1",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              final val = int.tryParse(controller.text) ?? 1;
              Navigator.pop(context, val);
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );

    if (qty != null && qty > 0) {
      form.addItem(part, qty);
    }
  }
}
