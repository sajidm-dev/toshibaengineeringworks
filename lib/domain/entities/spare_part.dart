class SparePart {
  final String id;
  final String? name;
  final String? description;
  final String? serialNumber;
  final String? imageUrl;
  final int lowLimit;
  final DateTime? insertedAt;
  final DateTime? updatedAt;
  final String? bucketId;

  SparePart({
    required this.id,
    this.name,
    this.description,
    this.serialNumber,
    this.imageUrl,
    this.lowLimit = 0,
    this.insertedAt,
    this.updatedAt,
    this.bucketId,
  });
}
