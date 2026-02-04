class StockMovement {
  final String id; // remoteId
  final String sparePartId;
  final int? quantityChange;
  final DateTime? insertedAt;
  final DateTime? updatedAt;

  StockMovement({
    required this.id,
    required this.sparePartId,
    this.quantityChange,
    this.insertedAt,
    this.updatedAt,
  });
}
