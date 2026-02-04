import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tew/core/theme/app_theme.dart';
import 'package:tew/domain/entities/dashboard_stats.dart';
import 'package:tew/presentation/providers/data_providers/dashboard_provider.dart';
import 'package:intl/intl.dart';
import 'package:tew/presentation/screens/crud/invoice_screen.dart';
import 'package:tew/presentation/screens/crud/issuance_screen.dart';
import 'package:tew/presentation/screens/crud/create_invoice_screen.dart';
import 'package:tew/presentation/screens/crud/create_issuance_screen.dart';
import 'package:tew/presentation/providers/form_providers/invoice_form_provider.dart';
import 'package:tew/presentation/providers/form_providers/issuance_form_provider.dart';
import 'package:tew/presentation/screens/low_stock_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dashProvider = context.watch<DashboardProvider>();

    final stats = dashProvider.stats;
    final lowStock = dashProvider.lowStockParts;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Overview",
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                    ),
                    Text(
                      "${stats.monthName} Summary",
                      style: const TextStyle(color: AppTheme.textBody),
                    ),
                  ],
                ),
                _buildQuickActions(context),
              ],
            ),
            const SizedBox(height: 32),

            // 2. Main Stats Tiles
            Row(
              children: [
                _buildStatTile(
                  context,
                  title: "Purchases",
                  today: stats.purchasedTodayQty,
                  month: stats.purchasedThisMonthQty,
                  total: stats.totalPurchasedQty,
                  icon: Icons.add_shopping_cart_rounded,
                  color: Colors.blueAccent,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const InvoiceScreen()),
                  ),
                ),
                const SizedBox(width: 20),
                _buildStatTile(
                  context,
                  title: "Issuances",
                  today: stats.issuedTodayQty,
                  month: stats.issuedThisMonthQty,
                  total: stats.totalIssuedQty,
                  icon: Icons.send_rounded,
                  color: Colors.orangeAccent,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const IssuanceScreen()),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // 3. Low Stock Alert (Consolidated) - Smaller & Moved Down
            if (lowStock.isNotEmpty &&
                !dashProvider.isLowStockSummaryHidden) ...[
              _buildLowStockConsolidatedCard(context, dashProvider),
              const SizedBox(height: 24),
            ],

            // 4. Activity & Top Parts
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: _buildActivityCard(context, stats.recentActivity),
                ),
                const SizedBox(width: 24),
                Expanded(child: _buildTopPartsCard(context, stats.topParts)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLowStockConsolidatedCard(
    BuildContext context,
    DashboardProvider provider,
  ) {
    final parts = provider.lowStockParts;
    final displayParts = parts.take(3).toList(); // Show fewer items by default

    return Container(
      decoration: BoxDecoration(
        color: Colors.redAccent.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16), // Smaller radius
        border: Border.all(color: Colors.redAccent.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ), // Reduced padding
            child: Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.redAccent,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Low Stock Alert (${parts.length} items)",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => provider.hideLowStockSummary(),
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppTheme.textBody,
                    size: 18,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
          const Divider(color: Colors.white10, height: 1),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: displayParts.length,
            separatorBuilder: (_, __) =>
                const Divider(color: Colors.white10, height: 1, indent: 64),
            itemBuilder: (context, index) {
              final p = displayParts[index];
              return ListTile(
                dense: true,
                leading: const Icon(
                  Icons.error_outline_rounded,
                  color: Colors.redAccent,
                  size: 16,
                ),
                title: Text(
                  p.sparePart.name ?? "Unknown",
                  style: const TextStyle(fontSize: 13, color: Colors.white),
                ),
                trailing: Text(
                  "${p.quantity.toInt()} / ${p.sparePart.lowLimit}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.redAccent,
                    fontSize: 12,
                  ),
                ),
              );
            },
          ),
          if (parts.length > 5) ...[
            const Divider(color: Colors.white10, height: 1),
            InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LowStockScreen()),
              ),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "See ${parts.length - 5} more items",
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 14,
                      color: Colors.redAccent,
                    ),
                  ],
                ),
              ),
            ),
          ] else
            const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildStatTile(
    BuildContext context, {
    required String title,
    required double today,
    required double month,
    required double total,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(icon, color: color, size: 24),
                  ),
                  _TrendIndicator(value: today),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style: const TextStyle(color: AppTheme.textBody, fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                "${total.toInt()}",
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _miniStat("Today", today),
                  const Spacer(),
                  _miniStat("This Month", month),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _miniStat(String label, double value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: AppTheme.textBody.withOpacity(0.5),
            fontSize: 10,
          ),
        ),
        Text(
          "${value.toInt()}",
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildActivityCard(
    BuildContext context,
    List<DailyActivity> activity,
  ) {
    return Container(
      height: 300,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Weekly Activity",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: activity.map((a) => _buildBar(context, a)).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBar(BuildContext context, DailyActivity activity) {
    final max = 100.0; // Simulated scale
    final pHeight = (activity.purchasedQty / max * 100).clamp(5.0, 100.0);
    final iHeight = (activity.issuedQty / max * 100).clamp(5.0, 100.0);

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              width: 8,
              height: pHeight,
              decoration: BoxDecoration(
                color: Colors.blueAccent.withOpacity(0.8),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 4),
            Container(
              width: 8,
              height: iHeight,
              decoration: BoxDecoration(
                color: Colors.orangeAccent.withOpacity(0.8),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          DateFormat('E').format(activity.date),
          style: const TextStyle(color: AppTheme.textBody, fontSize: 10),
        ),
      ],
    );
  }

  Widget _buildTopPartsCard(BuildContext context, List<TopPart> parts) {
    return Container(
      height: 300,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Top Issued Parts",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 16),
          if (parts.isEmpty)
            const Expanded(
              child: Center(
                child: Text(
                  "No activity",
                  style: TextStyle(color: AppTheme.textBody),
                ),
              ),
            ),
          ...parts.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      p.partName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                  Text(
                    "${p.totalIssuedQty.toInt()}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        _quickAction(
          context,
          "New Invoice",
          Icons.add_rounded,
          Colors.blueAccent,
          () {
            context.read<InvoiceFormProvider>().reset();
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CreateInvoiceScreen()),
            );
          },
        ),
        const SizedBox(width: 12),
        _quickAction(
          context,
          "Issue Items",
          Icons.send_rounded,
          Colors.orangeAccent,
          () {
            context.read<IssuanceFormProvider>().reset();
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CreateIssuanceScreen()),
            );
          },
        ),
      ],
    );
  }

  Widget _quickAction(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return ElevatedButton.icon(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withOpacity(0.1),
        foregroundColor: color,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      icon: Icon(icon, size: 20),
      label: Text(label),
    );
  }
}

class _TrendIndicator extends StatelessWidget {
  final double value;
  const _TrendIndicator({required this.value});

  @override
  Widget build(BuildContext context) {
    final isUp = value > 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isUp ? Colors.greenAccent.withOpacity(0.1) : Colors.white10,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            isUp ? Icons.trending_up : Icons.trending_flat,
            color: isUp ? Colors.greenAccent : AppTheme.textBody,
            size: 14,
          ),
          const SizedBox(width: 4),
          Text(
            isUp ? "Active" : "Stable",
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: isUp ? Colors.greenAccent : AppTheme.textBody,
            ),
          ),
        ],
      ),
    );
  }
}
