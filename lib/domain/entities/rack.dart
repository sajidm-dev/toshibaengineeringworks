class Rack {
  final String id;
  final String code;
  final DateTime? insertedAt;
  final DateTime? updatedAt;

  Rack({required this.id, required this.code, this.insertedAt, this.updatedAt});
}
