import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tew/core/theme/app_theme.dart';
import 'package:tew/core/utils/form_status.dart';
import 'package:tew/presentation/providers/data_providers/issuance_provider.dart';
import 'package:tew/presentation/providers/form_providers/issuance_form_provider.dart';
import 'package:tew/presentation/widgets/filter_dialog.dart';
import 'package:intl/intl.dart';
import 'package:tew/presentation/providers/data_providers/dashboard_provider.dart';
import 'package:tew/domain/entities/issuance.dart';
import 'package:tew/presentation/screens/transaction_detail_screen.dart';
import 'package:tew/presentation/screens/crud/create_issuance_screen.dart';
import 'package:tew/presentation/providers/data_providers/machine_provider.dart';
import 'package:tew/presentation/providers/data_providers/department_provider.dart';
import 'package:tew/presentation/providers/data_providers/spare_part_provider.dart';
import 'package:tew/presentation/widgets/selection_dialog.dart';
import 'package:tew/domain/entities/spare_part.dart';
import 'package:tew/domain/entities/machine.dart';
import 'package:tew/domain/entities/issuance_details.dart';

class IssuanceScreen extends StatelessWidget {
  const IssuanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dataProvider = context.watch<IssuanceProvider>();
    final dashStats = context.watch<DashboardProvider>().stats;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text("Issuance History"),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list_rounded),
            onPressed: () => _showFilterDialog(context),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Stats Header
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 12.0,
            ),
            child: Row(
              children: [
                _buildQuickStat(
                  context,
                  "Today",
                  dashStats.issuedTodayQty,
                  Colors.orangeAccent,
                ),
                const SizedBox(width: 16),
                _buildQuickStat(
                  context,
                  "This Month",
                  dashStats.issuedThisMonthQty,
                  Colors.orangeAccent,
                ),
              ],
            ),
          ),

          // Filter Chips
          _buildFilterChips(context, dataProvider),

          // List
          Expanded(
            child: dataProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    itemCount: dataProvider.filteredIssuances.length,
                    itemBuilder: (context, index) {
                      final details = dataProvider.filteredIssuances[index];
                      return _buildHistoryCard(context, details);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.read<IssuanceFormProvider>().reset();
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateIssuanceScreen()),
          );
        },
        icon: const Icon(Icons.send_rounded),
        label: const Text("Issue Parts"),
      ),
    );
  }

  Widget _buildQuickStat(
    BuildContext context,
    String label,
    double value,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppTheme.textBody, fontSize: 10),
          ),
          Text(
            "${value.toInt()}",
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(BuildContext context, IssuanceDetails details) {
    final targetName = details.target?.name ?? 'Unknown Target';
    final targetSubtitle = details.targetType == IssuanceTargetType.machine
        ? "Machine"
        : "Department";

    return Container(
      margin: const EdgeInsets.only(bottom: 8), // Reduced margin
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16), // Smaller radius
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => TransactionDetailScreen(details: details),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12), // Reduced padding
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          targetName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14, // Smaller
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          targetSubtitle,
                          style: TextStyle(
                            color: Colors.orangeAccent.withOpacity(0.7),
                            fontSize: 10, // Smaller
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    DateFormat(
                      'MMM dd, yyyy',
                    ).format(details.issuance.insertedAt ?? DateTime.now()),
                    style: const TextStyle(
                      color: AppTheme.textBody,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8), // Reduced spacing
              ...details.items
                  .take(3)
                  .map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 2), // Compact
                      child: Row(
                        children: [
                          const Icon(
                            Icons.circle,
                            size: 4,
                            color: Colors.orangeAccent,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item.sparePart.name ?? "Unknown Part",
                              style: const TextStyle(
                                color: AppTheme.textBody,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          Text(
                            "x${item.quantity.toInt()}",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              if (details.items.length > 3)
                Text(
                  "+ ${details.items.length - 3} more items",
                  style: TextStyle(
                    color: Colors.orangeAccent.withOpacity(0.8),
                    fontSize: 10,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                   // Compact Delete Button
                   InkWell(
                    onTap: () => _confirmDelete(context, details.issuance.id),
                     borderRadius: BorderRadius.circular(4),
                     child: const Padding(
                       padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                       child: Row(
                         children: [
                           Icon(Icons.delete_outline, size: 14, color: Colors.redAccent),
                           SizedBox(width: 4),
                           Text("Delete", style: TextStyle(color: Colors.redAccent, fontSize: 11)),
                         ],
                       ),
                     ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showFilterDialog(BuildContext context) {
    final provider = context.read<IssuanceProvider>();
    showDialog(
      context: context,
      builder: (dialogCtx) => FilterDialog(
        title: "Filter Issuances",
        options: [
          FilterOption(
            label: "Filter by Target",
            icon: Icons.track_changes_rounded,
            onTap: () => _showTargetSelector(context),
          ),
          FilterOption(
            label: "Filter by Part",
            icon: Icons.build_rounded,
            onTap: () => _showPartSelector(context),
          ),
          FilterOption(
            label: "Filter by Date",
            icon: Icons.calendar_today_rounded,
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: provider.selectedDate ?? DateTime.now(),
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
              );
              if (picked != null) provider.setDate(picked);
            },
          ),
          FilterOption(
            label: "Clear Filters",
            icon: Icons.clear_all_rounded,
            onTap: () => provider.clearFilters(),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Consumer<IssuanceFormProvider>(
          builder: (_, form, __) {
            return AlertDialog(
              title: const Text("Delete Issuance"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Are you sure? This will add stock back to inventory.",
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
                          final success = await form.delete(id);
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

  Widget _buildFilterChips(BuildContext context, IssuanceProvider provider) {
    if (provider.selectedTarget == null &&
        provider.selectedPart == null &&
        provider.selectedDate == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      child: Wrap(
        spacing: 8,
        children: [
          if (provider.selectedTarget != null)
            Chip(
              label: Text("Target: ${provider.selectedTarget.name}"),
              onDeleted: () => provider.setTarget(null),
              deleteIcon: const Icon(Icons.close, size: 16),
            ),
          if (provider.selectedPart != null)
            Chip(
              label: Text("Part: ${provider.selectedPart!.name}"),
              onDeleted: () => provider.setPart(null),
              deleteIcon: const Icon(Icons.close, size: 16),
            ),
          if (provider.selectedDate != null)
            Chip(
              label: Text(
                "Date: ${DateFormat('MMM dd, yyyy').format(provider.selectedDate!)}",
              ),
              onDeleted: () => provider.setDate(null),
              deleteIcon: const Icon(Icons.close, size: 16),
            ),
        ],
      ),
    );
  }

  void _showTargetSelector(BuildContext context) async {
    final provider = context.read<IssuanceProvider>();
    
    final selected = await showDialog<dynamic>(
      context: context,
      builder: (dialogCtx) => MultiProvider(
        providers: [
           ChangeNotifierProvider.value(value: context.read<MachineProvider>()),
           ChangeNotifierProvider.value(value: context.read<DepartmentProvider>()),
        ],
        builder: (ctx, _) {
           final mProvider = ctx.watch<MachineProvider>();
           final dProvider = ctx.watch<DepartmentProvider>();
           
           if (mProvider.isLoading || dProvider.isLoading) {
              return const Center(child: CircularProgressIndicator());
           }
           
           // Combine
           final allTargets = [...mProvider.machines, ...dProvider.departments];
           
           return SelectionDialog<dynamic>(
            title: "Select Target",
            items: allTargets,
            itemTitle: (t) => t.name ?? '',
            itemSubtitle: (t) => t is Machine ? "Machine" : "Department",
            searchMatcher: (t, q) =>
                t.name?.toLowerCase().contains(q.toLowerCase()) ?? false,
          );
        }
      ),
    );

    if (selected != null && context.mounted) {
      provider.setTarget(selected);
    }
  }

  void _showPartSelector(BuildContext context) async {
    final provider = context.read<IssuanceProvider>();

    final selected = await showDialog<SparePart>(
      context: context,
      builder: (dialogCtx) => Consumer<SparePartProvider>(
        builder: (ctx, partProvider, _) {
          if (partProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          return SelectionDialog<SparePart>(
            title: "Select Spare Part",
            items: partProvider.parts.map((pw) => pw.sparePart).toList(),
            itemTitle: (p) => p.name ?? '',
            itemSubtitle: (p) => p.serialNumber ?? '',
            searchMatcher: (p, q) =>
                p.name?.toLowerCase().contains(q.toLowerCase()) ?? false,
          );
        },
      ),
    );

    if (selected != null && context.mounted) {
      provider.setPart(selected);
    }
  }
}
