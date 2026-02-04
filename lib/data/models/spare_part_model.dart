import 'package:isar/isar.dart';

part 'spare_part_model.g.dart';

@collection
class SparePartModel {
  Id id = Isar.autoIncrement;

  late String remoteId; // Manually map your UUID 'id' to this

  String? name;

  String? description;

  String? serialNumber;

  String? imageUrl;

  int lowLimit = 0;

  DateTime? insertedAt;

  DateTime? updatedAt;

  String? bucketId;
}
