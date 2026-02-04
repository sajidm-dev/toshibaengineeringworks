import 'package:tew/data/models/bucket_model.dart';
import 'package:tew/domain/entities/bucket.dart';

BucketModel bucketFromJson(Map<String, dynamic> json) {
  return BucketModel()
    ..remoteId = json['id'] as String
    ..rackId = json['rack_id'] as String
    ..code = json['code'] as String?
    ..insertedAt = json['inserted_at'] != null
        ? DateTime.parse(json['inserted_at'])
        : null
    ..updatedAt = json['updated_at'] != null
        ? DateTime.parse(json['updated_at'])
        : null;
}

Bucket bucketFromIsar(BucketModel model) {
  return Bucket(
    id: model.remoteId,
    rackId: model.rackId,
    code: model.code,
    insertedAt: model.insertedAt,
    updatedAt: model.updatedAt,
  );
}

Map<String, dynamic> bucketToJson(Bucket bucket) {
  return {
    'id': bucket.id.isEmpty ? null : bucket.id,
    'rack_id': bucket.rackId,
    'code': bucket.code,
  };
}
