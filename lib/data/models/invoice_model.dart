import 'package:isar/isar.dart';

part 'invoice_model.g.dart';

@Collection()
class InvoiceModel {
  Id id = Isar.autoIncrement;

  late String remoteId;
  late String supplierId;
  DateTime? insertedAt;
  DateTime? updatedAt;
}
