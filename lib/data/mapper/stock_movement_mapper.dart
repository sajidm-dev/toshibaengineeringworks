import 'package:tew/data/models/stock_movement_model.dart';
import 'package:tew/domain/entities/stock_movement.dart';

StockMovementModel stockMovementFromJson(Map<String, dynamic> json) {
  return StockMovementModel()
    ..remoteId = json['id'] as String
    ..sparePartId = json['spare_part_id'] as String
    ..quantityChange = json['quantity_change'] as int?
    ..insertedAt = json['inserted_at'] != null
        ? DateTime.parse(json['inserted_at'])
        : null
    ..updatedAt = json['updated_at'] != null
        ? DateTime.parse(json['updated_at'])
        : null;
}

StockMovement stockMovementFromIsar(StockMovementModel model) {
  return StockMovement(
    id: model.remoteId,
    sparePartId: model.sparePartId,
    quantityChange: model.quantityChange,
    insertedAt: model.insertedAt,
    updatedAt: model.updatedAt,
  );
}

Map<String, dynamic> stockMovementToJson(StockMovement movement) {
  return {
    'id': movement.id.isEmpty ? null : movement.id,
    'spare_part_id': movement.sparePartId,
    'quantity_change': movement.quantityChange,
  };
}
