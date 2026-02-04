import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tew/core/theme/app_theme.dart';
import 'package:tew/presentation/providers/data_providers/dashboard_provider.dart';

class LowStockScreen extends StatelessWidget {
  const LowStockScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dashProvider = context.watch<DashboardProvider>();
    final lowStock = dashProvider.lowStockParts;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(title: const Text("Critical Stock Levels"), elevation: 0),
      body: lowStock.isEmpty
          ? const Center(
              child: Text(
                "All stock levels are healthy",
                style: TextStyle(color: AppTheme.textBody),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(24),
              itemCount: lowStock.length,
              itemBuilder: (context, index) {
                final partWithStock = lowStock[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.redAccent.withOpacity(0.1),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.redAccent.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.warning_amber_rounded,
                          color: Colors.redAccent,
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              partWithStock.sparePart.name ?? "Unknown Part",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              partWithStock.sparePart.serialNumber != null
                                  ? "Serial: ${partWithStock.sparePart.serialNumber!}"
                                  : "",
                              style: const TextStyle(
                                color: AppTheme.textBody,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            "${partWithStock.quantity.toInt()}",
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.redAccent,
                            ),
                          ),
                          Text(
                            "Limit: ${partWithStock.sparePart.lowLimit}",
                            style: const TextStyle(
                              color: AppTheme.textBody,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
