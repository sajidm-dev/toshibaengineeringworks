import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import 'package:tew/core/utils/data_source.dart';
import 'package:tew/data/models/department_model.dart';
import 'package:tew/data/models/supplier_model.dart';
import 'package:tew/data/models/machine_model.dart';
import 'package:tew/data/models/rack_model.dart';
import 'package:tew/data/models/bucket_model.dart';
import 'package:tew/data/models/spare_part_model.dart';
import 'package:tew/data/models/invoice_model.dart';
import 'package:tew/data/models/invoice_item_model.dart';
import 'package:tew/data/models/issuance_model.dart';
import 'package:tew/data/models/issuance_item_model.dart';
import 'package:tew/data/models/stock_movement_model.dart';
import 'package:tew/data/mapper/department_mapper.dart';
import 'package:tew/data/mapper/supplier_mapper.dart';
import 'package:tew/data/mapper/machine_mapper.dart';
import 'package:tew/data/mapper/rack_mapper.dart';
import 'package:tew/data/mapper/bucket_mapper.dart';
import 'package:tew/data/mapper/spare_part_mapper.dart';
import 'package:tew/data/mapper/invoice_mapper.dart';
import 'package:tew/data/mapper/invoice_item_mapper.dart';
import 'package:tew/data/mapper/issuance_mapper.dart';
import 'package:tew/data/mapper/issuance_item_mapper.dart';
import 'package:tew/data/mapper/stock_movement_mapper.dart';

class SyncService {
  final Isar isar = DataSource.isar;
  final supabase = DataSource.supabase;

  /// Fetch all tables from Supabase and refresh Isar
  Future<void> refreshAllData() async {
    await refreshDepartments();
    await refreshSuppliers();
    await refreshMachines();
    await refreshRacks();
    await refreshBuckets();
    await refreshSpareParts();
    await refreshInvoices();
    await refreshInvoiceItems();
    await refreshIssuances();
    await refreshIssuanceItems();
    await refreshStockMovements();
  }

  Future<void> refreshDepartments() async {
    try {
      final data = await supabase.from('departments').select();

      final departments = data.map(departmentFromJson).toList();

      await isar.writeTxn(() async {
        await isar.departmentModels.clear();
        await isar.departmentModels.putAll(departments);
      });
      debugPrint('Departments refreshed: ${departments.length} items.');
    } catch (e) {
      debugPrint('Failed to refresh departments: $e');
    }
  }

  Future<void> refreshSuppliers() async {
    try {
      final data = await supabase.from('suppliers').select();

      final suppliers = data.map(supplierFromJson).toList();

      await isar.writeTxn(() async {
        await isar.supplierModels.clear();
        await isar.supplierModels.putAll(suppliers);
      });
      debugPrint('Suppliers refreshed: ${suppliers.length} items.');
    } catch (e) {
      debugPrint('Failed to refresh suppliers: $e');
    }
  }

  Future<void> refreshMachines() async {
    try {
      final data = await supabase.from('machines').select();

      final machines = data.map(machineFromJson).toList();

      await isar.writeTxn(() async {
        await isar.machineModels.clear();
        await isar.machineModels.putAll(machines);
      });
      debugPrint('Machines refreshed: ${machines.length} items.');
    } catch (e) {
      debugPrint('Failed to refresh machines: $e');
    }
  }

  Future<void> refreshRacks() async {
    try {
      final data = await supabase.from('racks').select();

      final racks = data.map(rackFromJson).toList();

      await isar.writeTxn(() async {
        await isar.rackModels.clear();
        await isar.rackModels.putAll(racks);
      });
      debugPrint('Racks refreshed: ${racks.length} items.');
    } catch (e) {
      debugPrint('Failed to refresh racks: $e');
    }
  }

  Future<void> refreshBuckets() async {
    try {
      final data = await supabase.from('buckets').select();

      final buckets = data.map(bucketFromJson).toList();

      await isar.writeTxn(() async {
        await isar.bucketModels.clear();
        await isar.bucketModels.putAll(buckets);
      });
      debugPrint('Buckets refreshed: ${buckets.length} items.');
    } catch (e) {
      debugPrint('Failed to refresh buckets: $e');
    }
  }

  Future<void> refreshSpareParts() async {
    try {
      final data = await supabase.from('spare_parts').select();

      final spareParts = data.map(sparePartFromJson).toList();

      await isar.writeTxn(() async {
        await isar.sparePartModels.clear();
        await isar.sparePartModels.putAll(spareParts);
      });
      debugPrint('Spare parts refreshed: ${spareParts.length} items.');
    } catch (e) {
      debugPrint('Failed to refresh spare parts: $e');
    }
  }

  Future<void> refreshInvoices() async {
    try {
      final data = await supabase.from('invoices').select();

      final invoices = data.map(invoiceFromJson).toList();

      await isar.writeTxn(() async {
        await isar.invoiceModels.clear();
        await isar.invoiceModels.putAll(invoices);
      });
      debugPrint('Invoices refreshed: ${invoices.length} items.');
    } catch (e) {
      debugPrint('Failed to refresh invoices: $e');
    }
  }

  Future<void> refreshInvoiceItems() async {
    try {
      final data = await supabase.from('invoice_items').select();

      final items = data.map(invoiceItemFromJson).toList();

      await isar.writeTxn(() async {
        await isar.invoiceItemModels.clear();
        await isar.invoiceItemModels.putAll(items);
      });
      debugPrint('Invoice items refreshed: ${items.length} items.');
    } catch (e) {
      debugPrint('Failed to refresh invoice items: $e');
    }
  }

  Future<void> refreshIssuances() async {
    try {
      final data = await supabase.from('issuances').select();

      final issuances = data.map(issuanceFromJson).toList();

      await isar.writeTxn(() async {
        await isar.issuanceModels.clear();
        await isar.issuanceModels.putAll(issuances);
      });
      debugPrint('Issuances refreshed: ${issuances.length} items.');
    } catch (e) {
      debugPrint('Failed to refresh issuances: $e');
    }
  }

  Future<void> refreshIssuanceItems() async {
    try {
      final data = await supabase.from('issuance_items').select();

      final items = data.map(issuanceItemFromJson).toList();

      await isar.writeTxn(() async {
        await isar.issuanceItemModels.clear();
        await isar.issuanceItemModels.putAll(items);
      });
      debugPrint('Issuance items refreshed: ${items.length} items.');
    } catch (e) {
      debugPrint('Failed to refresh issuance items: $e');
    }
  }

  Future<void> refreshStockMovements() async {
    try {
      final data = await supabase.from('stock_movements').select();

      final movements = data.map(stockMovementFromJson).toList();

      await isar.writeTxn(() async {
        await isar.stockMovementModels.clear();
        await isar.stockMovementModels.putAll(movements);
      });
      debugPrint('Stock movements refreshed: ${movements.length} items.');
    } catch (e) {
      debugPrint('Failed to refresh stock movements: $e');
    }
  }
}
