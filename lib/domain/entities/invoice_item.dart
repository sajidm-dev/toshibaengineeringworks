class InvoiceItem {
  final String id; // remoteId
  final String invoiceId;
  final String sparePartId;
  final int? quantity;
  final DateTime? insertedAt;

  InvoiceItem({
    required this.id,
    required this.invoiceId,
    required this.sparePartId,
    this.quantity,
    this.insertedAt,
  });
}
