enum IssuanceTargetType { machine, department } // lowercase is conventional

class Issuance {
  final String id;
  final IssuanceTargetType targetType;
  final String targetId;
  final DateTime? insertedAt;
  final DateTime? updatedAt;

  Issuance({
    required this.id,
    required this.targetType,
    required this.targetId,
    this.insertedAt,
    this.updatedAt,
  });
}
