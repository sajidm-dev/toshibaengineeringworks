import 'package:tew/domain/entities/invoice.dart';
import 'package:tew/domain/entities/invoice_item_details.dart';
import 'package:tew/domain/entities/supplier.dart';

class InvoiceDetails {
  final Invoice invoice;
  final Supplier supplier;
  final List<InvoiceItemDetails> items;

  const InvoiceDetails({
    required this.invoice,
    required this.supplier,
    required this.items,
  });
}
