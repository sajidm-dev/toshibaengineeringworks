import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tew/core/utils/form_status.dart';
import 'package:tew/domain/entities/supplier.dart';
import 'package:tew/presentation/providers/data_providers/suppleir_provider.dart'; // Note: keep original filename if it exists, or update if renaming
import 'package:tew/presentation/providers/form_providers/supplier_form_provider.dart';
import 'package:tew/presentation/widgets/crud_list_card.dart';
import 'package:tew/presentation/widgets/search_field.dart';

class SupplierScreen extends StatelessWidget {
  const SupplierScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dataProvider = context.watch<SupplierProvider>();

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Suppliers",
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                SearchField(
                  hint: "Search suppliers...",
                  onChanged: (v) => dataProvider.setSearch(v),
                ),
              ],
            ),
          ),
          Expanded(
            child: dataProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 80),
                    itemCount: dataProvider.filteredSuppliers.length,
                    itemBuilder: (context, index) {
                      final supplier = dataProvider.filteredSuppliers[index];
                      return CrudListCard(
                        title: supplier.name ?? 'No Name',
                        subtitle: supplier.contact,
                        onEdit: () => _showSupplierDialog(context, supplier),
                        onDelete: () => _confirmDelete(context, supplier),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showSupplierDialog(context, null),
        icon: const Icon(Icons.add),
        label: const Text("Add Supplier"),
      ),
    );
  }

  void _showSupplierDialog(BuildContext context, Supplier? supplier) {
    final form = context.read<SupplierFormProvider>();
    if (supplier != null) {
      form.initForUpdate(supplier);
    } else {
      form.reset();
    }

    showDialog(
      context: context,
      builder: (context) => _SupplierFormDialog(supplier: supplier),
    );
  }

  void _confirmDelete(BuildContext context, Supplier supplier) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Consumer<SupplierFormProvider>(
          builder: (_, form, __) {
            return AlertDialog(
              title: const Text("Delete Supplier"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("Are you sure you want to delete ${supplier.name}?"),
                  if (form.status == FormStatus.error &&
                      form.error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      form.error!.message,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: form.status == FormStatus.submitting
                      ? null
                      : () {
                          Navigator.pop(dialogContext);
                          form.reset();
                        },
                  child: const Text("Cancel"),
                ),
                TextButton(
                  onPressed: form.status == FormStatus.submitting
                      ? null
                      : () async {
                          final success = await form.delete(supplier.id);
                          if (form.status == FormStatus.success &&
                              success &&
                              context.mounted) {
                            Navigator.pop(dialogContext);
                            form.reset();
                          }
                        },
                  child: form.status == FormStatus.submitting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text(
                          "Delete",
                          style: TextStyle(color: Colors.red),
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _SupplierFormDialog extends StatefulWidget {
  final Supplier? supplier;
  const _SupplierFormDialog({this.supplier});

  @override
  State<_SupplierFormDialog> createState() => _SupplierFormDialogState();
}

class _SupplierFormDialogState extends State<_SupplierFormDialog> {
  late TextEditingController _nameController;
  late TextEditingController _contactController;

  @override
  void initState() {
    super.initState();
    final form = context.read<SupplierFormProvider>();
    _nameController = TextEditingController(text: form.name);
    _contactController = TextEditingController(text: form.contact);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final form = context.watch<SupplierFormProvider>();

    return AlertDialog(
      title: Text(widget.supplier == null ? "Add Supplier" : "Edit Supplier"),
      content: SizedBox(
        width: 600,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (form.status == FormStatus.error && form.error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Text(
                    form.error!.message,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "Name *"),
                onChanged: (v) => form.setName(v),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _contactController,
                decoration: const InputDecoration(labelText: "Contact"),
                onChanged: (v) => form.setContact(v),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: () async {
            final result = widget.supplier == null
                ? await form.submitCreate()
                : await form.submitUpdate(widget.supplier!.id);
            if (result != null && context.mounted) Navigator.pop(context);
          },
          child: form.status == FormStatus.submitting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text("Save"),
        ),
      ],
    );
  }
}
