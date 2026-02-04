class Department {
  final String id; // remoteId
  final String? name;
  final String? description;
  final String? headName;
  final String? contact;
  final DateTime? insertedAt;
  final DateTime? updatedAt;

  Department({
    required this.id,
    this.name,
    this.description,
    this.headName,
    this.contact,
    this.insertedAt,
    this.updatedAt,
  });
}
