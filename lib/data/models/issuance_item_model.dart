import 'package:isar/isar.dart';

part 'issuance_item_model.g.dart';

@Collection()
class IssuanceItemModel {
  Id id = Isar.autoIncrement;

  late String remoteId;
  late String issuanceId;
  late String sparePartId;
  int quantity = 0;
  DateTime? insertedAt;
}
