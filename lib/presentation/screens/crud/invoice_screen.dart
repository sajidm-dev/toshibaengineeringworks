import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tew/core/theme/app_theme.dart';
import 'package:tew/core/utils/form_status.dart';
import 'package:tew/presentation/providers/data_providers/invoice_provider.dart';
import 'package:tew/presentation/providers/form_providers/invoice_form_provider.dart';
import 'package:tew/presentation/widgets/filter_dialog.dart';
import 'package:intl/intl.dart';
import 'package:tew/presentation/providers/data_providers/dashboard_provider.dart';
import 'package:tew/presentation/screens/transaction_detail_screen.dart';
import 'package:tew/presentation/screens/crud/create_invoice_screen.dart';
import 'package:tew/presentation/providers/data_providers/suppleir_provider.dart';
import 'package:tew/presentation/providers/data_providers/spare_part_provider.dart';
import 'package:tew/presentation/widgets/selection_dialog.dart';
import 'package:tew/domain/entities/supplier.dart';
import 'package:tew/domain/entities/spare_part.dart';
import 'package:tew/domain/entities/invoice_details.dart';

class InvoiceScreen extends StatelessWidget {
  const InvoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dataProvider = context.watch<InvoiceProvider>();
    final dashStats = context.watch<DashboardProvider>().stats;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text("Invoice History"),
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
                  dashStats.purchasedTodayQty,
                  Colors.blueAccent,
                ),
                const SizedBox(width: 16),
                _buildQuickStat(
                  context,
                  "This Month",
                  dashStats.purchasedThisMonthQty,
                  Colors.blueAccent,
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
                    itemCount: dataProvider.filteredInvoices.length,
                    itemBuilder: (context, index) {
                      final details = dataProvider.filteredInvoices[index];
                      return _buildHistoryCard(context, details);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.read<InvoiceFormProvider>().reset();
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateInvoiceScreen()),
          );
        },
        icon: const Icon(Icons.add_shopping_cart_rounded),
        label: const Text("New Invoice"),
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

  Widget _buildHistoryCard(BuildContext context, InvoiceDetails details) {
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
                    child: Text(
                      details.supplier.name ?? 'Unknown Supplier',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14, // Slightly smaller
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Text(
                    DateFormat(
                      'MMM dd, yyyy',
                    ).format(details.invoice.insertedAt ?? DateTime.now()),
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
                      padding: const EdgeInsets.only(bottom: 2), // Compact rows
                      child: Row(
                        children: [
                          const Icon(
                            Icons.circle,
                            size: 4, // Smaller bullet
                            color: Colors.blueAccent,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item.sparePart.name ?? "Unknown Part",
                              style: const TextStyle(
                                color: AppTheme.textBody,
                                fontSize: 12, // Smaller text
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
                    color: Colors.blueAccent.withOpacity(0.8),
                    fontSize: 10,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                   // Using stricter compact Delete button
                  InkWell(
                    onTap: () => _confirmDelete(context, details.invoice.id),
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
    final provider = context.read<InvoiceProvider>();
    showDialog(
      context: context,
      builder: (dialogCtx) => FilterDialog(
        title: "Filter Invoices",
        options: [
          FilterOption(
            label: "Filter by Supplier",
            icon: Icons.business_rounded,
            onTap: () => _showSupplierSelector(context),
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
        return Consumer<InvoiceFormProvider>(
          builder: (_, form, __) {
            return AlertDialog(
              title: const Text("Delete Invoice"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Are you sure? This will adjust stock levels back.",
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

  Widget _buildFilterChips(BuildContext context, InvoiceProvider provider) {
    if (provider.selectedSupplier == null &&
        provider.selectedPart == null &&
        provider.selectedDate == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      child: Wrap(
        spacing: 8,
        children: [
          if (provider.selectedSupplier != null)
            Chip(
              label: Text("Supplier: ${provider.selectedSupplier!.name}"),
              onDeleted: () => provider.setSupplier(null),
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

  void _showSupplierSelector(BuildContext context) async {
    final provider = context.read<InvoiceProvider>(); // Keep ref before async
    
    final selected = await showDialog<Supplier>(
      context: context,
      builder: (dialogCtx) => Consumer<SupplierProvider>(
        builder: (ctx, supplierProvider, _) {
          if (supplierProvider.isLoading) {
             return const Center(child: CircularProgressIndicator());
          }
          return SelectionDialog<Supplier>(
            title: "Select Supplier",
            items: supplierProvider.suppliers,
            itemTitle: (s) => s.name ?? '',
            searchMatcher: (s, q) =>
                s.name?.toLowerCase().contains(q.toLowerCase()) ?? false,
          );
        },
      ),
    );

    if (selected != null && context.mounted) {
      provider.setSupplier(selected);
    }
  }

  void _showPartSelector(BuildContext context) async {
    final provider = context.read<InvoiceProvider>();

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
