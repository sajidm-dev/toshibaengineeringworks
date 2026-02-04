import 'package:isar/isar.dart';

part 'bucket_model.g.dart';

@Collection()
class BucketModel {
  Id id = Isar.autoIncrement;

  late String remoteId;
  late String rackId;
  String? code;
  DateTime? insertedAt;
  DateTime? updatedAt;
}
