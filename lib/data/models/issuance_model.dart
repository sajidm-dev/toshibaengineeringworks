import 'package:isar/isar.dart';

part 'issuance_model.g.dart';

@Collection()
class IssuanceModel {
  Id id = Isar.autoIncrement;

  late String remoteId;
  String? targetType;
  late String targetId;
  DateTime? insertedAt;
  DateTime? updatedAt;
}
