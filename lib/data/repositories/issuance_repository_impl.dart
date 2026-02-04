import 'package:flutter/foundation.dart';
import 'package:collection/collection.dart';
import 'package:isar/isar.dart';
import 'package:tew/domain/entities/issuance.dart';
import 'package:tew/domain/entities/issuance_details.dart';
import 'package:tew/domain/entities/issuance_item_details.dart';
import 'package:tew/data/models/issuance_model.dart';
import 'package:tew/data/models/issuance_item_model.dart';
import 'package:tew/data/models/spare_part_model.dart';
import 'package:tew/data/models/machine_model.dart';
import 'package:tew/data/models/department_model.dart';
import 'package:tew/domain/repositories/issuance_repository.dart';
import 'package:tew/core/utils/data_source.dart';
import 'package:tew/core/services/sync_service.dart';
import 'package:async/async.dart';
import 'package:tew/data/mapper/issuance_mapper.dart';
import 'package:tew/data/mapper/spare_part_mapper.dart';
import 'package:tew/data/mapper/machine_mapper.dart';
import 'package:tew/data/mapper/department_mapper.dart';

class IssuanceRepositoryImpl implements IssuanceRepository {
  final _isar = DataSource.isar;
  final _supabase = DataSource.supabase;
  final _sync = SyncService();

  @override
  Future<List<IssuanceDetails>> getAll() async {
    final issuances = await _isar.issuanceModels.where().findAll();
    issuances.sort((a, b) =>
        (b.insertedAt ?? DateTime(0)).compareTo(a.insertedAt ?? DateTime(0)));

    List<IssuanceDetails> details = [];

    for (final issuance in issuances) {
      final items = await _isar.issuanceItemModels
          .filter()
          .issuanceIdEqualTo(issuance.remoteId)
          .findAll();

      List<IssuanceItemDetails> itemDetails = [];
      for (final item in items) {
        final sparePartModel = await _isar.sparePartModels
            .filter()
            .remoteIdEqualTo(item.sparePartId)
            .findFirst();

        if (sparePartModel != null) {
          itemDetails.add(
            IssuanceItemDetails(
              sparePart: sparePartFromIsar(sparePartModel),
              quantity: item.quantity,
            ),
          );
        }
      }

      dynamic target;
      // Case-insensitive check
      if (issuance.targetType!.toUpperCase() ==
          IssuanceTargetType.machine.name.toUpperCase()) {
        target = await _isar.machineModels
            .filter()
            .remoteIdEqualTo(issuance.targetId)
            .findFirst();
        target = target != null ? machineFromIsar(target) : null;
      } else {
        target = await _isar.departmentModels
            .filter()
            .remoteIdEqualTo(issuance.targetId)
            .findFirst();
        target = target != null ? departmentFromIsar(target) : null;
      }

      details.add(
        IssuanceDetails(
          issuance: issuanceFromIsar(issuance),
          targetType:
              IssuanceTargetType.values.firstWhereOrNull(
                (e) =>
                    e.name.toUpperCase() == issuance.targetType!.toUpperCase(),
              ) ??
              IssuanceTargetType.machine,
          target: target,
          items: itemDetails,
        ),
      );
    }

    return details;
  }

  @override
  Future<IssuanceDetails> getById(String id) async {
    final all = await getAll();
    return all.firstWhere((i) => i.issuance.id == id);
  }

  @override
  Future<IssuanceDetails> create(IssuanceDetails details) async {
    try {
      final issuanceRes = await _supabase
          .from('issuances')
          .insert({
            'target_type': details.targetType.name.toUpperCase(),
            'target_id': (details.target as dynamic).id,
          })
          .select()
          .single();

      final issuanceId = issuanceRes['id'] as String;
      final insertedAt = DateTime.parse(issuanceRes['inserted_at']);

      final items = details.items.map((e) {
        return {
          'issuance_id': issuanceId,
          'spare_part_id': e.sparePart.id,
          'quantity': e.quantity,
        };
      }).toList();

      await _supabase.from('issuance_items').insert(items);

      try {
        await _sync.refreshIssuances();
        await _sync.refreshIssuanceItems();
        await _sync.refreshStockMovements();
      } catch (e) {
        debugPrint('Warning: Issuance created but failed to sync: $e');
      }

      // Return a manually constructed object to ensure it shows up immediately
      return IssuanceDetails(
        issuance: Issuance(
          id: issuanceId,
          targetType: details.targetType,
          targetId: (details.target as dynamic).id,
          insertedAt: insertedAt,
        ),
        targetType: details.targetType,
        target: details.target,
        items: details.items,
      );
    } catch (e) {
      throw Exception('Failed to create issuance: $e');
    }
  }

  @override
  Future<void> delete(String id) async {
    try {
      await _supabase.rpc(
        'delete_issuance_safe',
        params: {'p_issuance_id': id},
      );
      try {
        await _sync.refreshIssuances();
        await _sync.refreshIssuanceItems();
        await _sync.refreshStockMovements();
      } catch (e) {
        // Log but ignore sync errors here
        debugPrint('Warning: Issuance deleted but failed to sync: $e');
      }
    } catch (e) {
      throw Exception('Failed to delete issuance: $e');
    }
  }

  @override
  Stream<List<IssuanceDetails>> watchAll() {
    return StreamGroup.merge([
      Stream.value(null),
      _isar.issuanceModels.watchLazy(),
      _isar.issuanceItemModels.watchLazy(),
      _isar.machineModels.watchLazy(),
      _isar.departmentModels.watchLazy(),
      _isar.sparePartModels.watchLazy(),
    ]).asyncMap((_) => getAll());
  }
}
