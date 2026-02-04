import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:tew/core/theme/app_theme.dart';
import 'dart:typed_data';

class PdfPreviewScreen extends StatelessWidget {
  final Future<Uint8List> Function(dynamic format) pdfBuilder;
  final String title;

  const PdfPreviewScreen({
    super.key,
    required this.pdfBuilder,
    this.title = "PDF Preview",
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Row(
        children: [
          // PDF Content Area
          Expanded(
            child: Container(
              margin: const EdgeInsets.fromLTRB(24, 0, 8, 24),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              clipBehavior: Clip.antiAlias,
              child: PdfPreview(
                build: pdfBuilder,
                allowPrinting: true,
                allowSharing: true,
                canChangePageFormat: false,
                useActions: false, // We use our custom actions
                loadingWidget: const Center(
                  child: CircularProgressIndicator(color: AppTheme.primary),
                ),
                pdfPreviewPageDecoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Sidebar Actions (Chrome-like)
          Container(
            width: 80,
            margin: const EdgeInsets.fromLTRB(8, 0, 24, 24),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withOpacity(0.05)),
            ),
            child: Column(
              children: [
                const SizedBox(height: 24),
                _ActionButton(
                  icon: Icons.print_rounded,
                  label: "Print",
                  onTap: () async {
                    final bytes = await pdfBuilder(null);
                    await Printing.layoutPdf(onLayout: (_) => bytes);
                  },
                ),
                const SizedBox(height: 16),
                _ActionButton(
                  icon: Icons.share_rounded,
                  label: "Share",
                  onTap: () async {
                    final bytes = await pdfBuilder(null);
                    await Printing.sharePdf(
                      bytes: bytes,
                      filename: "document.pdf",
                    );
                  },
                ),
                const SizedBox(height: 16),
                _ActionButton(
                  icon: Icons.download_rounded,
                  label: "Save",
                  onTap: () async {
                    final bytes = await pdfBuilder(null);
                    // On desktop, this triggers a save dialog
                    await Printing.sharePdf(
                      bytes: bytes,
                      filename: "document.pdf",
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                icon,
                color: Theme.of(context).primaryColor,
                size: 24,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: Theme.of(context).textTheme.bodySmall?.color,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
