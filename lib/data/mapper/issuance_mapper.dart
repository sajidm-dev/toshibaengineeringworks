import 'package:tew/data/models/issuance_model.dart';
import 'package:tew/domain/entities/issuance.dart';

IssuanceModel issuanceFromJson(Map<String, dynamic> json) {
  return IssuanceModel()
    ..remoteId = json['id'] as String
    ..targetType = json['target_type'] as String?
    ..targetId = json['target_id'] as String
    ..insertedAt = json['inserted_at'] != null
        ? DateTime.parse(json['inserted_at'])
        : null
    ..updatedAt = json['updated_at'] != null
        ? DateTime.parse(json['updated_at'])
        : null;
}

Issuance issuanceFromIsar(IssuanceModel model) {
  // convert string to enum, case-insensitive
  final type = (model.targetType ?? '').toLowerCase() == 'machine'
      ? IssuanceTargetType.machine
      : IssuanceTargetType.department;

  return Issuance(
    id: model.remoteId,
    targetType: type,
    targetId: model.targetId,
    insertedAt: model.insertedAt,
    updatedAt: model.updatedAt,
  );
}

Map<String, dynamic> issuanceToJson(Issuance issuance) {
  return {
    'id': issuance.id.isEmpty ? null : issuance.id,
    'target_type': issuance.targetType.name.toUpperCase(), // enum to string
    'target_id': issuance.targetId,
  };
}
