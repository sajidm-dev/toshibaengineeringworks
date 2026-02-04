import 'package:isar/isar.dart';

part 'department_model.g.dart';

@Collection()
class DepartmentModel {
  Id id = Isar.autoIncrement;

  late String remoteId;
  String? name;
  String? description;
  String? headName;
  String? contact;
  DateTime? insertedAt;
  DateTime? updatedAt;
}
