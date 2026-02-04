import 'package:isar/isar.dart';

part 'machine_model.g.dart';

@Collection()
class MachineModel {
  Id id = Isar.autoIncrement;

  late String remoteId;
  String? name;
  String? description;
  DateTime? insertedAt;
  DateTime? updatedAt;
}
