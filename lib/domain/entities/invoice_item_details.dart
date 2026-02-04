import 'package:tew/domain/entities/spare_part.dart';

class InvoiceItemDetails {
  final SparePart sparePart;
  final int quantity;

  const InvoiceItemDetails({required this.sparePart, required this.quantity});
}
