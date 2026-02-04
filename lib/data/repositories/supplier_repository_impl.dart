// supplier_repository_impl.dart
import 'package:flutter/rendering.dart';
import 'package:isar/isar.dart';
import 'package:tew/domain/entities/supplier.dart';
import 'package:tew/data/models/supplier_model.dart';
import 'package:tew/data/mapper/supplier_mapper.dart';
import 'package:tew/domain/repositories/supplier_repository.dart';
import 'package:tew/core/utils/data_source.dart';
import 'package:tew/core/services/sync_service.dart';

class SupplierRepositoryImpl implements SupplierRepository {
  final _isar = DataSource.isar;
  final _supabase = DataSource.supabase;
  final SyncService _syncService = SyncService();

  @override
  Future<List<Supplier>> getAll() async {
    final list = await _isar.supplierModels.where().findAll();
    list.sort((a, b) =>
        (b.insertedAt ?? DateTime(0)).compareTo(a.insertedAt ?? DateTime(0)));
    return list.map(supplierFromIsar).toList();
  }

  @override
  Future<Supplier?> getById(String id) async {
    final model = await _isar.supplierModels
        .filter()
        .remoteIdEqualTo(id)
        .findFirst();
    return model != null ? supplierFromIsar(model) : null;
  }

  @override
  Future<Supplier> create(Supplier supplier) async {
    try {
      await _supabase.from('suppliers').insert(supplierToJson(supplier));

      try {
        await _syncService.refreshSuppliers();
      } catch (e) {
        // Log but ignore sync errors here
        debugPrint('Warning: Supplier created but failed to sync: $e');
      }
      return (await getById(supplier.id))!;
    } catch (e) {
      throw Exception('Failed to create supplier: $e');
    }
  }

  @override
  Future<Supplier> update(Supplier supplier) async {
    try {
      await _supabase
          .from('suppliers')
          .update(supplierToJson(supplier))
          .eq('id', supplier.id);

      try {
        await _syncService.refreshSuppliers();
      } catch (e) {
        // Log but ignore sync errors here
        debugPrint('Warning: Supplier updated but failed to sync: $e');
      }
      return (await getById(supplier.id))!;
    } catch (e) {
      throw Exception('Failed to update supplier: $e');
    }
  }

  @override
  Future<void> delete(String id) async {
    try {
      await _supabase.rpc(
        'delete_supplier_safe',
        params: {'p_supplier_id': id},
      );

      try {
        await _syncService.refreshSuppliers();
      } catch (e) {
        // Log but ignore sync errors here
        debugPrint('Warning: Supplier deleted but failed to sync: $e');
      }
    } catch (e) {
      throw Exception('Failed to delete supplier: $e');
    }
  }

  @override
  Stream<List<Supplier>> watchAll() {
    return _isar.supplierModels
        .where()
        .watch(fireImmediately: true)
        .map((models) => models.map(supplierFromIsar).toList());
  }
}
