class IssuanceItem {
  final String id; // remoteId
  final String issuanceId;
  final String sparePartId;
  final int? quantity;
  final DateTime? insertedAt;

  IssuanceItem({
    required this.id,
    required this.issuanceId,
    required this.sparePartId,
    this.quantity,
    this.insertedAt,
  });
}
