// domain/bucket.dart
class Bucket {
  final String id; // remoteId
  final String rackId; // remoteId of the rack
  final String? code;
  final DateTime? insertedAt;
  final DateTime? updatedAt;

  Bucket({
    required this.id,
    required this.rackId,
    this.code,
    this.insertedAt,
    this.updatedAt,
  });
}
