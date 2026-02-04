import 'package:isar/isar.dart';

part 'invoice_item_model.g.dart';

@Collection()
class InvoiceItemModel {
  Id id = Isar.autoIncrement;

  late String remoteId;
  late String invoiceId;
  late String sparePartId;
  int quantity = 0;
  DateTime? insertedAt;
}
