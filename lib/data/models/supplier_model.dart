import 'package:isar/isar.dart';

part 'supplier_model.g.dart';

@Collection()
class SupplierModel {
  Id id = Isar.autoIncrement;

  late String remoteId;
  String? name;
  String? contact;
  DateTime? insertedAt;
  DateTime? updatedAt;
}
