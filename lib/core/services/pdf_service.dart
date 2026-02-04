import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:tew/domain/entities/invoice_details.dart';
import 'package:tew/domain/entities/issuance_details.dart';
import 'package:intl/intl.dart';

class PdfService {
  static Future<Uint8List> generateInvoicePdf(InvoiceDetails details) async {
    final pdf = pw.Document();

    final dateStr = DateFormat(
      'MMM dd, yyyy HH:mm',
    ).format(details.invoice.insertedAt ?? DateTime.now());

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildHeader("INVOICE", details.invoice.id, dateStr),
              pw.SizedBox(height: 20),
              _buildTargetInfo("Supplier", details.supplier.name ?? 'Unknown'),
              pw.SizedBox(height: 20),
              _buildItemsTable(
                details.items
                    .map(
                      (e) => _PdfItem(
                        e.sparePart.name ?? '',
                        e.quantity.toDouble(),
                        e.sparePart.serialNumber ?? '',
                      ),
                    )
                    .toList(),
              ),
              pw.Spacer(),
              _buildFooter(),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  static Future<Uint8List> generateIssuancePdf(IssuanceDetails details) async {
    final pdf = pw.Document();

    final dateStr = DateFormat(
      'MMM dd, yyyy HH:mm',
    ).format(details.issuance.insertedAt ?? DateTime.now());
    final targetName = details.target?.name ?? 'Unknown';

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildHeader("ISSUANCE", details.issuance.id, dateStr),
              pw.SizedBox(height: 20),
              _buildTargetInfo(
                "Target (${details.targetType.name})",
                targetName,
              ),
              pw.SizedBox(height: 20),
              _buildItemsTable(
                details.items
                    .map(
                      (e) => _PdfItem(
                        e.sparePart.name ?? '',
                        e.quantity.toDouble(),
                        e.sparePart.serialNumber ?? '',
                      ),
                    )
                    .toList(),
              ),
              pw.Spacer(),
              _buildFooter(),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildHeader(String title, String id, String date) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              title,
              style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
            ),
            pw.Text("ID: $id", style: const pw.TextStyle(fontSize: 10)),
          ],
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [pw.Text("Date: $date")],
        ),
      ],
    );
  }

  static pw.Widget _buildTargetInfo(String label, String name) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
      ),
      child: pw.Row(
        children: [
          pw.Text(
            "$label: ",
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.Text(name),
        ],
      ),
    );
  }

  static pw.Widget _buildItemsTable(List<_PdfItem> items) {
    return pw.TableHelper.fromTextArray(
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
      headers: ['Item Name', 'Serial Number', 'Quantity'],
      data: items
          .map((i) => [i.name, i.serial, i.quantity.toString()])
          .toList(),
    );
  }

  static pw.Widget _buildFooter() {
    return pw.Column(
      children: [
        pw.Divider(),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text("Receiver Signature: _________________"),
            pw.Text("Issuer Signature: _________________"),
          ],
        ),
        pw.SizedBox(height: 20),
        pw.Center(
          child: pw.Text(
            "Powered by TEW Inventory System",
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey),
          ),
        ),
      ],
    );
  }
}

class _PdfItem {
  final String name;
  final double quantity;
  final String serial;
  _PdfItem(this.name, this.quantity, this.serial);
}
