import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tew/core/utils/form_status.dart';
import 'package:tew/domain/entities/department.dart';
import 'package:tew/presentation/providers/data_providers/department_provider.dart';
import 'package:tew/presentation/providers/form_providers/department_form_provider.dart';
import 'package:tew/presentation/widgets/crud_list_card.dart';
import 'package:tew/presentation/widgets/search_field.dart';

class DepartmentScreen extends StatefulWidget {
  const DepartmentScreen({super.key});

  @override
  State<DepartmentScreen> createState() => _DepartmentScreenState();
}

class _DepartmentScreenState extends State<DepartmentScreen> {
  @override
  Widget build(BuildContext context) {
    final dataProvider = context.watch<DepartmentProvider>();

    return Scaffold(
      body: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Departments",
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                SearchField(
                  hint: "Search departments...",
                  onChanged: (v) => dataProvider.setSearch(v),
                ),
              ],
            ),
          ),
          // List
          Expanded(
            child: dataProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 80),
                    itemCount: dataProvider.filteredDepartments.length,
                    itemBuilder: (context, index) {
                      final dept = dataProvider.filteredDepartments[index];
                      return CrudListCard(
                        title: dept.name ?? 'No Name',
                        subtitle: dept.description,
                        onEdit: () => _showDeptDialog(context, dept),
                        onDelete: () => _confirmDelete(context, dept),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 16),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showDeptDialog(context, null),
        icon: const Icon(Icons.add),
        label: const Text("Add Department"),
      ),
    );
  }

  void _confirmDelete(BuildContext context, Department dept) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Consumer<DepartmentFormProvider>(
          builder: (_, form, __) {
            return AlertDialog(
              title: const Text("Delete Department"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("Are you sure you want to delete ${dept.name}?"),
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
                          final success = await form.delete(dept.id);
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

  void _showDeptDialog(BuildContext context, Department? dept) {
    final form = context.read<DepartmentFormProvider>();
    if (dept != null) {
      form.initForUpdate(dept);
    } else {
      form.reset();
    }

    showDialog(
      context: context,
      builder: (context) => _DepartmentFormDialog(dept: dept),
    );
  }
}

class _DepartmentFormDialog extends StatefulWidget {
  final Department? dept;
  const _DepartmentFormDialog({this.dept});

  @override
  State<_DepartmentFormDialog> createState() => _DepartmentFormDialogState();
}

class _DepartmentFormDialogState extends State<_DepartmentFormDialog> {
  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TextEditingController _headController;
  late TextEditingController _contactController;

  @override
  void initState() {
    super.initState();
    final form = context.read<DepartmentFormProvider>();
    _nameController = TextEditingController(text: form.name);
    _descController = TextEditingController(text: form.description);
    _headController = TextEditingController(text: form.headName);
    _contactController = TextEditingController(text: form.contact);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _headController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final form = context.watch<DepartmentFormProvider>();

    return AlertDialog(
      title: Text(widget.dept == null ? "Add Department" : "Edit Department"),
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
                controller: _descController,
                decoration: const InputDecoration(labelText: "Description"),
                onChanged: (v) => form.setDescription(v),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _headController,
                decoration: const InputDecoration(labelText: "Head Name"),
                onChanged: (v) => form.setHeadName(v),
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
            final result = widget.dept == null
                ? await form.submitCreate()
                : await form.submitUpdate(widget.dept!.id);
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
