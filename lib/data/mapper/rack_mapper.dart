import 'package:tew/data/models/rack_model.dart';
import 'package:tew/domain/entities/rack.dart';

RackModel rackFromJson(Map<String, dynamic> json) {
  return RackModel()
    ..remoteId = json['id'] as String
    ..code = json['code'] as String
    ..insertedAt = json['inserted_at'] != null
        ? DateTime.parse(json['inserted_at'])
        : null
    ..updatedAt = json['updated_at'] != null
        ? DateTime.parse(json['updated_at'])
        : null;
}

Rack rackFromIsar(RackModel model) {
  return Rack(
    id: model.remoteId,
    code: model.code,
    insertedAt: model.insertedAt,
    updatedAt: model.updatedAt,
  );
}

Map<String, dynamic> rackToJson(Rack rack) {
  return {'id': rack.id.isEmpty ? null : rack.id, 'code': rack.code};
}
