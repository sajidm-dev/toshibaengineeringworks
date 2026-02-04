import 'package:flutter/foundation.dart';
import 'package:isar/isar.dart';
import 'package:tew/domain/entities/invoice_details.dart';
import 'package:tew/domain/entities/invoice_item_details.dart';
import 'package:tew/data/models/invoice_model.dart';
import 'package:tew/data/models/invoice_item_model.dart';
import 'package:tew/data/models/spare_part_model.dart';
import 'package:tew/data/models/supplier_model.dart';
import 'package:tew/domain/repositories/invoice_repository.dart';
import 'package:tew/core/utils/data_source.dart';
import 'package:tew/core/services/sync_service.dart';
import 'package:async/async.dart';
import 'package:tew/data/mapper/invoice_mapper.dart';
import 'package:tew/data/mapper/supplier_mapper.dart';
import 'package:tew/data/mapper/spare_part_mapper.dart';

class InvoiceRepositoryImpl implements InvoiceRepository {
  final _isar = DataSource.isar;
  final _supabase = DataSource.supabase;
  final _sync = SyncService();

  @override
  Future<List<InvoiceDetails>> getAll() async {
    final invoices = await _isar.invoiceModels.where().findAll();
    invoices.sort((a, b) =>
        (b.insertedAt ?? DateTime(0)).compareTo(a.insertedAt ?? DateTime(0)));

    List<InvoiceDetails> details = [];

    for (final invoice in invoices) {
      final supplierModel = await _isar.supplierModels
          .filter()
          .remoteIdEqualTo(invoice.supplierId)
          .findFirst();

      final invoiceItems = await _isar.invoiceItemModels
          .filter()
          .invoiceIdEqualTo(invoice.remoteId)
          .findAll();

      List<InvoiceItemDetails> itemDetails = [];
      for (final item in invoiceItems) {
        final sparePartModel = await _isar.sparePartModels
            .filter()
            .remoteIdEqualTo(item.sparePartId)
            .findFirst();

        if (sparePartModel != null) {
          itemDetails.add(
            InvoiceItemDetails(
              sparePart: sparePartFromIsar(sparePartModel),
              quantity: item.quantity,
            ),
          );
        }
      }

      if (supplierModel != null) {
        details.add(
          InvoiceDetails(
            invoice: invoiceFromIsar(invoice),
            supplier: supplierFromIsar(supplierModel),
            items: itemDetails,
          ),
        );
      }
    }

    return details;
  }

  @override
  Future<InvoiceDetails> getById(String id) async {
    final all = await getAll();
    return all.firstWhere((inv) => inv.invoice.id == id);
  }

  @override
  Future<InvoiceDetails> create(InvoiceDetails invoiceDetails) async {
    try {
      // Create invoice in Supabase
      final response = await _supabase.from('invoices').insert({
        'supplier_id': invoiceDetails.supplier.id,
      }).select();

      final invoiceId = response[0]['id'] as String;

      // Insert invoice items
      for (final item in invoiceDetails.items) {
        await _supabase.from('invoice_items').insert({
          'invoice_id': invoiceId,
          'spare_part_id': item.sparePart.id,
          'quantity': item.quantity,
        });
      }

      // Refresh cache
      try {
        await _sync.refreshInvoices();
        await _sync.refreshInvoiceItems();
        await _sync.refreshStockMovements();
      } catch (e) {
        // Log but ignore sync errors here
        debugPrint('Warning: Invoice created but failed to sync: $e');
      }

      return (await getById(invoiceId));
    } catch (e) {
      throw Exception('Failed to create invoice: $e');
    }
  }

  @override
  Future<void> delete(String id) async {
    try {
      await _supabase.rpc('delete_invoice_safe', params: {'p_invoice_id': id});

      try {
        await _sync.refreshInvoices();
        await _sync.refreshInvoiceItems();
        await _sync.refreshStockMovements();
      } catch (e) {
        // Log but ignore sync errors here
        debugPrint('Warning: Invoice deleted but failed to sync: $e');
      }
    } catch (e) {
      throw Exception('Failed to delete invoice: $e');
    }
  }

  @override
  Stream<List<InvoiceDetails>> watchAll() {
    return StreamGroup.merge([
      Stream.value(null),
      _isar.invoiceModels.watchLazy(),
      _isar.invoiceItemModels.watchLazy(),
      _isar.supplierModels.watchLazy(),
      _isar.sparePartModels.watchLazy(),
    ]).asyncMap((_) => getAll());
  }
}
