import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tew/core/utils/form_status.dart';
import 'package:tew/domain/entities/machine.dart';
import 'package:tew/presentation/providers/data_providers/machine_provider.dart';
import 'package:tew/presentation/providers/form_providers/machine_form_provider.dart';
import 'package:tew/presentation/widgets/crud_list_card.dart';
import 'package:tew/presentation/widgets/search_field.dart';

class MachineScreen extends StatelessWidget {
  const MachineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dataProvider = context.watch<MachineProvider>();

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Machines",
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                SearchField(
                  hint: "Search machines...",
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
                    itemCount: dataProvider.filteredMachines.length,
                    itemBuilder: (context, index) {
                      final machine = dataProvider.filteredMachines[index];
                      return CrudListCard(
                        title: machine.name ?? 'No Name',
                        subtitle: machine.description,
                        onEdit: () => _showMachineDialog(context, machine),
                        onDelete: () => _confirmDelete(context, machine),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showMachineDialog(context, null),
        icon: const Icon(Icons.add),
        label: const Text("Add Machine"),
      ),
    );
  }

  void _showMachineDialog(BuildContext context, Machine? machine) {
    final form = context.read<MachineFormProvider>();
    if (machine != null) {
      form.initForUpdate(machine);
    } else {
      form.reset();
    }

    showDialog(
      context: context,
      builder: (context) => _MachineFormDialog(machine: machine),
    );
  }

  void _confirmDelete(BuildContext context, Machine machine) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Consumer<MachineFormProvider>(
          builder: (_, form, __) {
            return AlertDialog(
              title: const Text("Delete Machine"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("Are you sure you want to delete ${machine.name}?"),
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
                          final success = await form.delete(machine.id);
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

class _MachineFormDialog extends StatefulWidget {
  final Machine? machine;
  const _MachineFormDialog({this.machine});

  @override
  State<_MachineFormDialog> createState() => _MachineFormDialogState();
}

class _MachineFormDialogState extends State<_MachineFormDialog> {
  late TextEditingController _nameController;
  late TextEditingController _descController;

  @override
  void initState() {
    super.initState();
    final form = context.read<MachineFormProvider>();
    _nameController = TextEditingController(text: form.name);
    _descController = TextEditingController(text: form.description);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final form = context.watch<MachineFormProvider>();

    return AlertDialog(
      title: Text(widget.machine == null ? "Add Machine" : "Edit Machine"),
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
            final result = widget.machine == null
                ? await form.submitCreate()
                : await form.submitUpdate(widget.machine!.id);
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
