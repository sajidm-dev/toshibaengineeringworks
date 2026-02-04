import 'package:tew/data/models/invoice_item_model.dart';
import 'package:tew/domain/entities/invoice_item.dart';

InvoiceItemModel invoiceItemFromJson(Map<String, dynamic> json) {
  return InvoiceItemModel()
    ..remoteId = json['id'] as String
    ..invoiceId = json['invoice_id'] as String
    ..sparePartId = json['spare_part_id'] as String
    ..quantity = json['quantity'] as int
    ..insertedAt = json['inserted_at'] != null
        ? DateTime.parse(json['inserted_at'])
        : null;
}

InvoiceItem invoiceItemFromIsar(InvoiceItemModel model) {
  return InvoiceItem(
    id: model.remoteId,
    invoiceId: model.invoiceId,
    sparePartId: model.sparePartId,
    quantity: model.quantity,
    insertedAt: model.insertedAt,
  );
}

Map<String, dynamic> invoiceItemToJson(InvoiceItem item) {
  return {
    'id': item.id.isEmpty ? null : item.id,
    'invoice_id': item.invoiceId,
    'spare_part_id': item.sparePartId,
    'quantity': item.quantity,
  };
}
