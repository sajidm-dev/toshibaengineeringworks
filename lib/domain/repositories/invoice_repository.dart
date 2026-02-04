import 'package:tew/domain/entities/invoice_details.dart';

abstract class InvoiceRepository {
  Future<List<InvoiceDetails>> getAll();

  Future<InvoiceDetails> getById(String id);

  /// Creates invoice + invoice_items
  Future<InvoiceDetails> create(InvoiceDetails invoice);

  /// delete_invoice_safe RPC
  Future<void> delete(String id);

  Stream<List<InvoiceDetails>> watchAll();
}
