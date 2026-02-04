import 'package:tew/domain/entities/spare_part.dart';

import '../models/spare_part_model.dart';

SparePartModel sparePartFromJson(Map<String, dynamic> json) {
  return SparePartModel()
    ..remoteId = json['id'] as String
    ..name = json['name'] as String?
    ..description = json['description'] as String?
    ..serialNumber = json['serial_number'] as String?
    ..imageUrl = json['image_url'] as String?
    ..lowLimit = (json['low_limit'] as int?) ?? 0
    ..insertedAt = json['inserted_at'] != null
        ? DateTime.parse(json['inserted_at'])
        : null
    ..updatedAt = json['updated_at'] != null
        ? DateTime.parse(json['updated_at'])
        : null
    ..bucketId = json['bucket_id'] as String?;
}

SparePart sparePartFromIsar(SparePartModel model) {
  return SparePart(
    id: model.remoteId,
    name: model.name,
    description: model.description,
    serialNumber: model.serialNumber,
    imageUrl: model.imageUrl,
    lowLimit: model.lowLimit,
    insertedAt: model.insertedAt,
    updatedAt: model.updatedAt,
    bucketId: model.bucketId,
  );
}

Map<String, dynamic> sparePartToJson(SparePart part) {
  return {
    'id': part.id.isEmpty ? null : part.id,
    'name': part.name,
    'description': part.description,
    'serial_number': part.serialNumber,
    'image_url': part.imageUrl,
    'low_limit': part.lowLimit,
    'bucket_id': part.bucketId,
  };
}
