import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tew/core/theme/app_theme.dart';
import 'package:tew/core/utils/form_status.dart';
import 'package:tew/domain/entities/rack_with_buckets.dart';
import 'package:tew/presentation/providers/data_providers/rack_provider.dart';
import 'package:tew/presentation/providers/form_providers/rack_form_provider.dart';

class RackScreen extends StatefulWidget {
  const RackScreen({super.key});

  @override
  State<RackScreen> createState() => _RackScreenState();
}

class _RackScreenState extends State<RackScreen> {
  RackWithBuckets? _selectedRack;

  @override
  Widget build(BuildContext context) {
    final dataProvider = context.watch<RackProvider>();
    final racks = dataProvider.racks;

    // Auto-select first rack if none selected
    if (_selectedRack == null && racks.isNotEmpty) {
      _selectedRack = racks.first;
    } else if (_selectedRack != null) {
      // Keep selection in sync with provider data
      try {
        _selectedRack = racks.firstWhere((r) => r.rack.id == _selectedRack!.rack.id);
      } catch (_) {
        _selectedRack = racks.isNotEmpty ? racks.first : null;
      }
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text("Manage Warehouse"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Row(
        children: [
          // Left Column: Racks List
          Container(
            width: 350,
            decoration: BoxDecoration(
              border: Border(
                right: BorderSide(color: Colors.white.withOpacity(0.05)),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Racks",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_box_rounded),
                        color: Theme.of(context).primaryColor,
                        onPressed: () => _showAddRackDialog(context),
                        tooltip: "Add Rack",
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: dataProvider.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: racks.length,
                          itemBuilder: (context, index) {
                            final rack = racks[index];
                            final isSelected = _selectedRack?.rack.id == rack.rack.id;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: ListTile(
                                title: Text(
                                  "Rack: ${rack.rack.code}",
                                  style: TextStyle(
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                    color: isSelected ? Colors.white : AppTheme.textBody,
                                  ),
                                ),
                                subtitle: Text(
                                  "${rack.buckets.length} Buckets",
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.white.withOpacity(0.7)
                                        : AppTheme.textBody.withOpacity(0.7),
                                  ),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                selected: isSelected,
                                selectedTileColor: Theme.of(context).primaryColor.withOpacity(0.15),
                                onTap: () => setState(() => _selectedRack = rack),
                                trailing: isSelected
                                    ? IconButton(
                                        icon: const Icon(
                                          Icons.delete_outline_rounded,
                                          color: Colors.redAccent,
                                          size: 20,
                                        ),
                                        onPressed: () => _confirmDeleteRack(context, rack),
                                      )
                                    : null,
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),

          // Right Column: Bucket Details
          Expanded(
            child: _selectedRack == null
                ? const Center(
                    child: Text(
                      "Select a rack to see its buckets",
                      style: TextStyle(color: AppTheme.textBody),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Rack: ${_selectedRack!.rack.code}",
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "${_selectedRack!.buckets.length} Buckets total",
                                  style: const TextStyle(color: AppTheme.textBody),
                                ),
                              ],
                            ),
                            const Spacer(),
                            ElevatedButton.icon(
                              onPressed: () => _addBucket(context, _selectedRack!),
                              icon: const Icon(Icons.add_rounded),
                              label: const Text("Add Bucket"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Theme.of(context).primaryColor,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: _selectedRack!.buckets.isEmpty
                            ? Center(
                                child: Text(
                                  "No buckets in this rack",
                                  style: TextStyle(
                                    color: AppTheme.textBody.withOpacity(0.5),
                                  ),
                                ),
                              )
                            : GridView.builder(
                                padding: const EdgeInsets.all(32),
                                gridDelegate:
                                    const SliverGridDelegateWithMaxCrossAxisExtent(
                                  maxCrossAxisExtent: 150,
                                  crossAxisSpacing: 16,
                                  mainAxisSpacing: 16,
                                  childAspectRatio: 1.5,
                                ),
                                itemCount: _selectedRack!.buckets.length,
                                itemBuilder: (context, index) {
                                  final bucket = _selectedRack!.buckets[index];
                                  return Container(
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).cardColor,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: Colors.white.withOpacity(0.05),
                                      ),
                                    ),
                                    child: Stack(
                                      children: [
                                        Center(
                                          child: Text(
                                            bucket.code ?? '',
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          top: 4,
                                          right: 4,
                                          child: IconButton(
                                            icon: const Icon(
                                              Icons.close_rounded,
                                              size: 16,
                                              color: Colors.redAccent,
                                            ),
                                            onPressed: () =>
                                                _confirmDeleteBucket(context, bucket),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  void _showAddRackDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const _AddRackDialog(),
    );
  }

  void _addBucket(BuildContext context, RackWithBuckets rack) async {
    final form = context.read<RackFormProvider>();
    final success = await form.addBucket(rack.rack.id);
    if (!success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(form.error?.message ?? "Failed to add bucket")),
      );
    }
  }

  void _confirmDeleteRack(BuildContext context, RackWithBuckets rack) {
    showDialog(
      context: context,
      builder: (dialogContext) => Consumer<RackFormProvider>(
        builder: (_, form, __) => AlertDialog(
          title: const Text("Delete Rack"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Delete rack ${rack.rack.code} and all its buckets?"),
              if (form.status == FormStatus.error && form.error != null) ...[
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
                      final ok = await form.deleteRack(rack.rack.id);
                      if (ok && context.mounted) {
                        Navigator.pop(dialogContext);
                        form.reset();
                        setState(() => _selectedRack = null);
                      }
                    },
              child: form.status == FormStatus.submitting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text("Delete", style: TextStyle(color: Colors.redAccent)),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteBucket(BuildContext context, dynamic bucket) {
    showDialog(
      context: context,
      builder: (dialogContext) => Consumer<RackFormProvider>(
        builder: (_, form, __) => AlertDialog(
          title: const Text("Delete Bucket"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Delete bucket ${bucket.code}?"),
              if (form.status == FormStatus.error && form.error != null) ...[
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
                      final ok = await form.deleteBucket(bucket.id);
                      if (ok && context.mounted) {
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
                  : const Text("Delete", style: TextStyle(color: Colors.redAccent)),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddRackDialog extends StatefulWidget {
  const _AddRackDialog();

  @override
  State<_AddRackDialog> createState() => _AddRackDialogState();
}

class _AddRackDialogState extends State<_AddRackDialog> {
  int count = 1;

  @override
  Widget build(BuildContext context) {
    return Consumer<RackFormProvider>(
      builder: (context, form, _) => AlertDialog(
        title: const Text("Add New Rack"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("How many buckets should this rack have?"),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: count > 1 && form.status != FormStatus.submitting
                      ? () => setState(() => count--)
                      : null,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Text(
                    "$count",
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: form.status != FormStatus.submitting
                      ? () => setState(() => count++)
                      : null,
                ),
              ],
            ),
            if (form.status == FormStatus.error && form.error != null) ...[
              const SizedBox(height: 16),
              Text(
                form.error!.message,
                style: const TextStyle(color: Colors.redAccent),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: form.status == FormStatus.submitting
                ? null
                : () {
                    Navigator.pop(context);
                    form.reset();
                  },
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: form.status == FormStatus.submitting
                ? null
                : () async {
                    form.setBucketCount(count);
                    final result = await form.submitCreate();
                    if (result != null && context.mounted) {
                      Navigator.pop(context);
                      form.reset();
                    }
                  },
            child: form.status == FormStatus.submitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text("Create"),
          ),
        ],
      ),
    );
  }
}
