import 'package:tew/data/models/issuance_item_model.dart';
import 'package:tew/domain/entities/issuance_item.dart';

IssuanceItemModel issuanceItemFromJson(Map<String, dynamic> json) {
  return IssuanceItemModel()
    ..remoteId = json['id'] as String
    ..issuanceId = json['issuance_id'] as String
    ..sparePartId = json['spare_part_id'] as String
    ..quantity = json['quantity'] as int
    ..insertedAt = json['inserted_at'] != null
        ? DateTime.parse(json['inserted_at'])
        : null;
}

IssuanceItem issuanceItemFromIsar(IssuanceItemModel model) {
  return IssuanceItem(
    id: model.remoteId,
    issuanceId: model.issuanceId,
    sparePartId: model.sparePartId,
    quantity: model.quantity,
    insertedAt: model.insertedAt,
  );
}

Map<String, dynamic> issuanceItemToJson(IssuanceItem item) {
  return {
    'id': item.id.isEmpty ? null : item.id,
    'issuance_id': item.issuanceId,
    'spare_part_id': item.sparePartId,
    'quantity': item.quantity,
  };
}
