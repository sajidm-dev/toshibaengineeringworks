class Invoice {
  final String id; // remoteId
  final String supplierId;
  final DateTime? insertedAt;
  final DateTime? updatedAt;

  Invoice({
    required this.id,
    required this.supplierId,
    this.insertedAt,
    this.updatedAt,
  });
}
