class Supplier {
  final String id; // remoteId
  final String? name;
  final String? contact;
  final DateTime? insertedAt;
  final DateTime? updatedAt;

  Supplier({
    required this.id,
    this.name,
    this.contact,
    this.insertedAt,
    this.updatedAt,
  });
}
