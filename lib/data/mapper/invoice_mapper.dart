import 'package:tew/data/models/invoice_model.dart';
import 'package:tew/domain/entities/invoice.dart';

InvoiceModel invoiceFromJson(Map<String, dynamic> json) {
  return InvoiceModel()
    ..remoteId = json['id'] as String
    ..supplierId = json['supplier_id'] as String
    ..insertedAt = json['inserted_at'] != null
        ? DateTime.parse(json['inserted_at'])
        : null
    ..updatedAt = json['updated_at'] != null
        ? DateTime.parse(json['updated_at'])
        : null;
}

Invoice invoiceFromIsar(InvoiceModel model) {
  return Invoice(
    id: model.remoteId,
    supplierId: model.supplierId,
    insertedAt: model.insertedAt,
    updatedAt: model.updatedAt,
  );
}

Map<String, dynamic> invoiceToJson(Invoice invoice) {
  return {
    'id': invoice.id.isEmpty ? null : invoice.id,
    'supplier_id': invoice.supplierId,
  };
}
