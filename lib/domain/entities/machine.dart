class Machine {
  final String id; // remoteId
  final String? name;
  final String? description;
  final DateTime? insertedAt;
  final DateTime? updatedAt;

  Machine({
    required this.id,
    this.name,
    this.description,
    this.insertedAt,
    this.updatedAt,
  });
}
