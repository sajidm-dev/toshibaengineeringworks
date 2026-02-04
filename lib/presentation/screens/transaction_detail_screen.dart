import 'package:flutter/material.dart';
import 'package:tew/core/theme/app_theme.dart';
import 'package:tew/domain/entities/invoice_details.dart';
import 'package:tew/core/services/pdf_service.dart';
import 'package:intl/intl.dart';
import 'package:tew/presentation/screens/pdf_preview_screen.dart';

class TransactionDetailScreen extends StatelessWidget {
  final dynamic details; // InvoiceDetails or IssuanceDetails

  const TransactionDetailScreen({super.key, required this.details});

  @override
  Widget build(BuildContext context) {
    final bool isInvoice = details is InvoiceDetails;
    final String title = isInvoice ? "Invoice Details" : "Issuance Details";
    final String id = isInvoice ? details.invoice.id : details.issuance.id;
    final DateTime? date = isInvoice
        ? details.invoice.insertedAt
        : details.issuance.insertedAt;
    final String targetName = isInvoice
        ? details.supplier.name ?? 'Unknown'
        : details.target?.name ?? 'Unknown';
    final items = details.items;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_rounded),
            onPressed: () => _showPdfPreview(context),
            tooltip: "View PDF",
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Info
            _buildInfoCard(
              context,
              children: [
                _infoRow("ID", id),
                _infoRow(
                  "Date",
                  DateFormat(
                    'MMM dd, yyyy HH:mm',
                  ).format(date ?? DateTime.now()),
                ),
                _infoRow(isInvoice ? "Supplier" : "Issued To", targetName),
              ],
            ),
            const SizedBox(height: 32),
            const Text(
              "Items",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            ...items.map((item) => _buildItemTile(context, item)),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(
    BuildContext context, {
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        children:
            children
                .expand(
                  (w) => [
                    w,
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Divider(color: Colors.white10, height: 1),
                    ),
                  ],
                )
                .toList()
              ..removeLast(),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppTheme.textBody)),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildItemTile(BuildContext context, dynamic item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.build_rounded,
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
                  item.sparePart.name ?? "Unknown Part",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  "Serial: ${item.sparePart.serialNumber ?? 'N/A'}",
                  style: const TextStyle(
                    color: AppTheme.textBody,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            "x${item.quantity.toInt()}",
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  void _showPdfPreview(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PdfPreviewScreen(
          title: details is InvoiceDetails ? "Invoice PDF" : "Issuance PDF",
          pdfBuilder: (format) => details is InvoiceDetails
              ? PdfService.generateInvoicePdf(details)
              : PdfService.generateIssuancePdf(details),
        ),
      ),
    );
  }
}
