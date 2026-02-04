import 'dart:io';
import 'package:collection/collection.dart';

import 'package:flutter/foundation.dart';
import 'package:isar/isar.dart';
import 'package:tew/core/services/sync_service.dart';
import 'package:tew/core/utils/data_source.dart';
import 'package:tew/data/mapper/bucket_mapper.dart';
import 'package:tew/data/mapper/spare_part_mapper.dart';
import 'package:tew/data/models/bucket_model.dart';
import 'package:tew/data/models/spare_part_model.dart';
import 'package:tew/data/models/stock_movement_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:async/async.dart';
import 'package:tew/domain/entities/spare_part_with_stock.dart';
import 'package:tew/domain/repositories/spare_part_repository.dart';

class SparePartRepositoryImpl implements SparePartRepository {
  final _isar = DataSource.isar;
  final _supabase = DataSource.supabase;
  final _sync = SyncService();

  @override
  Future<List<SparePartWithStock>> getAll() async {
    final parts = await _isar.sparePartModels.where().findAll();
    parts.sort((a, b) =>
        (b.insertedAt ?? DateTime(0)).compareTo(a.insertedAt ?? DateTime(0)));
    final movements = await _isar.stockMovementModels.where().findAll();
    final buckets = await _isar.bucketModels.where().findAll();

    return parts.map((part) {
      final quantity = movements
          .where((m) => m.sparePartId == part.remoteId)
          .fold<int>(0, (sum, m) => sum + (m.quantityChange ?? 0));

      final bucket = buckets.firstWhereOrNull(
        (b) => b.remoteId == part.bucketId,
      );

      return SparePartWithStock(
        sparePart: sparePartFromIsar(part),
        quantity: quantity,
        bucket: bucket != null ? bucketFromIsar(bucket) : null,
      );
    }).toList();
  }

  @override
  Future<SparePartWithStock?> getById(String id) async {
    final buckets = await _isar.bucketModels.where().findAll();
    final part = await _isar.sparePartModels
        .filter()
        .remoteIdEqualTo(id)
        .findFirst();

    if (part == null) return null;

    final quantity = await _isar.stockMovementModels
        .filter()
        .sparePartIdEqualTo(id)
        .findAll()
        .then(
          (list) =>
              list.fold<int>(0, (sum, m) => sum + (m.quantityChange ?? 0)),
        );

    final bucket = buckets.firstWhereOrNull((b) => b.remoteId == part.bucketId);

    return SparePartWithStock(
      sparePart: sparePartFromIsar(part),
      quantity: quantity,
      bucket: bucket != null ? bucketFromIsar(bucket) : null,
    );
  }

  @override
  Future<SparePartWithStock> create(
    SparePartWithStock part, {
    File? imageFile,
  }) async {
    try {
      String? imageUrl = part.sparePart.imageUrl;

      if (imageFile != null) {
        // OPTIONAL upload
        final path = '${part.sparePart.id}.jpg';
        await _supabase.storage
            .from('spare-part-images')
            .upload(path, imageFile);
        imageUrl = _supabase.storage
            .from('spare-part-images')
            .getPublicUrl(path);
      }

      await _supabase.from('spare_parts').insert({
        ...sparePartToJson(part.sparePart),
        'image_url': imageUrl,
      });

      try {
        await _sync.refreshSpareParts();
        await _sync.refreshStockMovements();
      } catch (e) {
        // Log but ignore sync errors here
        debugPrint('Warning: Spare part created but failed to sync: $e');
      }

      return (await getById(part.sparePart.id))!;
    } catch (e) {
      throw Exception('Failed to create spare part: $e');
    }
  }

  @override
  Future<SparePartWithStock> update(
    SparePartWithStock part, {
    File? imageFile,
  }) async {
    try {
      String? imageUrl = part.sparePart.imageUrl;

      if (imageFile != null) {
        final path = '${part.sparePart.id}.jpg';
        await _supabase.storage
            .from('spare-part-images')
            .upload(path, imageFile, fileOptions: FileOptions(upsert: true));
        imageUrl = _supabase.storage
            .from('spare-part-images')
            .getPublicUrl(path);
      }

      await _supabase
          .from('spare_parts')
          .update({...sparePartToJson(part.sparePart), 'image_url': imageUrl})
          .eq('id', part.sparePart.id);

      try {
        await _sync.refreshSpareParts();
        await _sync.refreshStockMovements();
      } catch (e) {
        // Log but ignore sync errors here
        debugPrint('Warning: Spare part updated but failed to sync: $e');
      }

      return (await getById(part.sparePart.id))!;
    } catch (e) {
      throw Exception('Failed to update spare part: $e');
    }
  }

  @override
  Future<void> delete(String id) async {
    try {
      await _supabase.rpc(
        'delete_spare_part_safe',
        params: {'p_spare_part_id': id},
      );
      try {
        await _sync.refreshSpareParts();
        await _sync.refreshStockMovements();
      } catch (e) {
        // Log but ignore sync errors here
        debugPrint('Warning: Spare part deleted but failed to sync: $e');
      }
    } catch (e) {
      throw Exception('Failed to delete spare part: $e');
    }
  }

  @override
  Stream<List<SparePartWithStock>> watchAll() {
    return StreamGroup.merge([
      Stream.value(null),
      _isar.sparePartModels.watchLazy(),
      _isar.stockMovementModels.watchLazy(),
      _isar.bucketModels.watchLazy(),
    ]).asyncMap((_) => getAll());
  }
}
