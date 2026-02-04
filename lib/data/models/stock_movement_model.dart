import 'package:isar/isar.dart';

part 'stock_movement_model.g.dart';

@Collection()
class StockMovementModel {
  Id id = Isar.autoIncrement;

  late String remoteId;
  late String sparePartId;
  int? quantityChange;
  DateTime? insertedAt;
  DateTime? updatedAt;
}
