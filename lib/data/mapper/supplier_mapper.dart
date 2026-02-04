import 'package:tew/data/models/supplier_model.dart';
import 'package:tew/domain/entities/supplier.dart';

SupplierModel supplierFromJson(Map<String, dynamic> json) {
  return SupplierModel()
    ..remoteId = json['id'] as String
    ..name = json['name'] as String?
    ..contact = json['contact'] as String?
    ..insertedAt = json['inserted_at'] != null
        ? DateTime.parse(json['inserted_at'])
        : null
    ..updatedAt = json['updated_at'] != null
        ? DateTime.parse(json['updated_at'])
        : null;
}

Supplier supplierFromIsar(SupplierModel model) {
  return Supplier(
    id: model.remoteId,
    name: model.name,
    contact: model.contact,
    insertedAt: model.insertedAt,
    updatedAt: model.updatedAt,
  );
}

Map<String, dynamic> supplierToJson(Supplier supplier) {
  return {
    'id': supplier.id.isEmpty ? null : supplier.id,
    'name': supplier.name,
    'contact': supplier.contact,
  };
}
