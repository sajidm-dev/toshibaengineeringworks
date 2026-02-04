import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tew/core/utils/form_status.dart';
import 'package:tew/domain/entities/spare_part_with_stock.dart';
import 'package:tew/presentation/providers/data_providers/spare_part_provider.dart';
import 'package:tew/presentation/providers/data_providers/bucket_provider.dart';
import 'package:tew/presentation/providers/form_providers/spare_part_form_provider.dart';
import 'package:tew/presentation/widgets/crud_list_card.dart';
import 'package:tew/presentation/widgets/search_field.dart';
import 'package:tew/core/theme/app_theme.dart';
import 'package:cached_network_image/cached_network_image.dart';

class SparePartScreen extends StatelessWidget {
  const SparePartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dataProvider = context.watch<SparePartProvider>();

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Spare Parts",
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                SearchField(
                  hint: "Search parts...",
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
                    itemCount: dataProvider.filteredParts.length,
                    itemBuilder: (context, index) {
                      final item = dataProvider.filteredParts[index];
                      final isLowStock =
                          item.quantity <= item.sparePart.lowLimit;
                      final badgeColor = isLowStock
                          ? Colors.redAccent
                          : Colors.green;
                      final bucketCode = item.sparePart.bucketId != null
                          ? "Bucket: ${item.bucket!.code}"
                          : null;

                      return CrudListCard(
                        title: item.sparePart.name ?? 'No Name',
                        subtitle: item.sparePart.description,
                        secondaryBadgeText: bucketCode,
                        badgeText: "Qty: ${item.quantity.toInt()}",
                        badgeColor: badgeColor,
                        leading: item.sparePart.imageUrl != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: CachedNetworkImage(
                                  imageUrl: item.sparePart.imageUrl!,
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                  errorWidget: (c, u, e) =>
                                      const Icon(Icons.image_not_supported),
                                ),
                              )
                            : null,
                        onEdit: () => _showPartDialog(context, item),
                        onDelete: () => _confirmDelete(context, item),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showPartDialog(context, null),
        icon: const Icon(Icons.add),
        label: const Text("Add Part"),
      ),
    );
  }

  void _showPartDialog(BuildContext context, SparePartWithStock? part) {
    final form = context.read<SparePartFormProvider>();
    if (part != null) {
      form.initForUpdate(part);
    } else {
      form.reset();
    }

    showDialog(
      context: context,
      builder: (context) => _SparePartFormDialog(part: part),
    );
  }

  void _confirmDelete(BuildContext context, SparePartWithStock item) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Consumer<SparePartFormProvider>(
          builder: (_, form, __) {
            return AlertDialog(
              title: const Text("Delete Part"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Are you sure you want to delete ${item.sparePart.name}?",
                  ),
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
                          final success = await form.delete(item.sparePart.id);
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

class _SparePartFormDialog extends StatefulWidget {
  final SparePartWithStock? part;
  const _SparePartFormDialog({this.part});

  @override
  State<_SparePartFormDialog> createState() => _SparePartFormDialogState();
}

class _SparePartFormDialogState extends State<_SparePartFormDialog> {
  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TextEditingController _serialController;
  late TextEditingController _lowLimitController;

  @override
  void initState() {
    super.initState();
    final form = context.read<SparePartFormProvider>();
    _nameController = TextEditingController(text: form.name);
    _descController = TextEditingController(text: form.description);
    _serialController = TextEditingController(text: form.serialNumber);
    _lowLimitController = TextEditingController(text: form.lowLimit.toString());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _serialController.dispose();
    _lowLimitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final form = context.watch<SparePartFormProvider>();
    final bucketProvider = context.watch<BucketProvider>();

    return AlertDialog(
      title: Text(widget.part == null ? "Add Part" : "Edit Part"),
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
              // Image Picker
              GestureDetector(
                onTap: () => form.pickImage(),
                child: Container(
                  width: double.infinity,
                  height: 150,
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white.withOpacity(0.1)),
                  ),
                  child: form.imageFile != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            form.imageFile!,
                            fit: BoxFit.contain,
                          ),
                        )
                      : (form.existingImageUrl != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: CachedNetworkImage(
                                  imageUrl: form.existingImageUrl!,
                                  fit: BoxFit.contain,
                                  errorWidget: (c, u, e) =>
                                      const Icon(Icons.add_a_photo_outlined),
                                ),
                              )
                            : const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_a_photo_outlined,
                                    color: AppTheme.textBody,
                                    size: 32,
                                  ),
                                  SizedBox(height: 8),
                                  const Text(
                                    "Add Image",
                                    style: TextStyle(color: AppTheme.textBody),
                                  ),
                                ],
                              )),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "Name *"),
                onChanged: (v) => form.setName(v),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _descController,
                decoration: const InputDecoration(labelText: "Description"),
                onChanged: (v) => form.setDescription(v),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _serialController,
                decoration: const InputDecoration(labelText: "Serial Number"),
                onChanged: (v) => form.setSerialNumber(v),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _lowLimitController,
                decoration: const InputDecoration(labelText: "Low Limit"),
                keyboardType: TextInputType.number,
                onChanged: (v) => form.setLowLimit(int.tryParse(v) ?? 0),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: form.bucketId,
                decoration: const InputDecoration(
                  labelText: "Bucket / Location",
                ),
                items: [
                  const DropdownMenuItem(value: null, child: Text("None")),
                  ...bucketProvider.buckets.map(
                    (b) => DropdownMenuItem(
                      value: b.id,
                      child: Text("Bucket: ${b.code ?? b.id}"),
                    ),
                  ),
                ],
                onChanged: (v) => form.setBucketId(v),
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
            final result = widget.part == null
                ? await form.submitCreate()
                : await form.submitUpdate(widget.part!.sparePart.id);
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
