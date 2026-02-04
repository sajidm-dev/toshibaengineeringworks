// bucket_repository_impl.dart
import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import 'package:tew/domain/entities/bucket.dart';
import 'package:tew/data/models/bucket_model.dart';
import 'package:tew/data/mapper/bucket_mapper.dart';
import 'package:tew/domain/repositories/bucket_repository.dart';
import 'package:tew/core/utils/data_source.dart';
import 'package:tew/core/services/sync_service.dart';

class BucketRepositoryImpl implements BucketRepository {
  final _isar = DataSource.isar;
  final _supabase = DataSource.supabase;
  final SyncService _syncService = SyncService();

  @override
  Future<List<Bucket>> getAll() async {
    final list = await _isar.bucketModels.where().findAll();
    return list.map(bucketFromIsar).toList();
  }

  @override
  Future<Bucket?> getById(String id) async {
    final model = await _isar.bucketModels
        .filter()
        .remoteIdEqualTo(id)
        .findFirst();
    return model != null ? bucketFromIsar(model) : null;
  }

  @override
  Future<Bucket> create(Bucket bucket) async {
    try {
      await _supabase.from('buckets').insert(bucketToJson(bucket));

      try {
        await _syncService.refreshBuckets();
      } catch (e) {
        // Log but ignore sync errors here
        debugPrint('Warning: Bucket created but failed to sync: $e');
      }
      return (await getById(bucket.id))!;
    } catch (e) {
      throw Exception('Failed to create bucket: $e');
    }
  }

  @override
  Future<Bucket> update(Bucket bucket) async {
    try {
      await _supabase
          .from('buckets')
          .update(bucketToJson(bucket))
          .eq('id', bucket.id);

      await _syncService.refreshBuckets();
      return (await getById(bucket.id))!;
    } catch (e) {
      throw Exception('Failed to update bucket: $e');
    }
  }

  @override
  Future<void> delete(String id) async {
    try {
      await _supabase.rpc('delete_bucket_safe', params: {'p_bucket_id': id});

      await _syncService.refreshBuckets();
    } catch (e) {
      throw Exception('Failed to delete bucket: $e');
    }
  }

  @override
  Stream<List<Bucket>> watchAll() {
    return _isar.bucketModels
        .where()
        .watch(fireImmediately: true)
        .map((models) => models.map(bucketFromIsar).toList());
  }
}
