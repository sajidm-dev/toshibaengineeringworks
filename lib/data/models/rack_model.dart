import 'package:isar/isar.dart';

part 'rack_model.g.dart';

@Collection()
class RackModel {
  Id id = Isar.autoIncrement;

  late String remoteId;
  late String code;
  DateTime? insertedAt;
  DateTime? updatedAt;
}
