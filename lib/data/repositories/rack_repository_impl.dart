import 'package:flutter/foundation.dart';
import 'package:isar/isar.dart';
import 'package:tew/data/models/bucket_model.dart';
import 'package:tew/data/models/rack_model.dart';
import 'package:tew/domain/entities/rack_with_buckets.dart';
import 'package:tew/domain/entities/bucket.dart';
import 'package:tew/domain/repositories/rack_repository.dart';
import 'package:tew/core/utils/data_source.dart';
import 'package:tew/core/services/sync_service.dart';
import 'package:async/async.dart';
import 'package:tew/data/mapper/rack_mapper.dart';
import 'package:tew/data/mapper/bucket_mapper.dart';

class RackRepositoryImpl implements RackRepository {
  final _isar = DataSource.isar;
  final _supabase = DataSource.supabase;
  final _sync = SyncService();

  @override
  Future<List<RackWithBuckets>> getAll() async {
    final racks = await _isar.rackModels.where().findAll();
    List<RackWithBuckets> result = [];

    for (final rack in racks) {
      final buckets = await _isar.bucketModels
          .filter()
          .rackIdEqualTo(rack.remoteId)
          .findAll();

      result.add(
        RackWithBuckets(
          rack: rackFromIsar(rack),
          buckets: buckets.map(bucketFromIsar).toList(),
        ),
      );
    }

    return result;
  }

  @override
  Future<RackWithBuckets?> getById(String id) async {
    final rack = await _isar.rackModels
        .filter()
        .remoteIdEqualTo(id)
        .findFirst();

    if (rack == null) return null;

    final buckets = await _isar.bucketModels
        .filter()
        .rackIdEqualTo(rack.remoteId)
        .findAll();

    return RackWithBuckets(
      rack: rackFromIsar(rack),
      buckets: buckets.map(bucketFromIsar).toList(),
    );
  }

  @override
  Future<RackWithBuckets> create(int bucketCount) async {
    try {
      // Call RPC that creates rack + bucketCount buckets
      final response = await _supabase
          .rpc(
            'create_rack_with_buckets',
            params: {'bucket_count': bucketCount},
          )
          .select();

      if (response.isEmpty) {
        throw Exception('Failed to create rack');
      }

      final rackId = response[0]['id'] as String;

      // Refresh racks and buckets in cache
      try {
        await _sync.refreshRacks();
        await _sync.refreshBuckets();
      } catch (e) {
        // Log but ignore sync errors here
        debugPrint('Warning: Rack created but failed to sync: $e');
      }

      return (await getById(rackId))!;
    } catch (e) {
      throw Exception('Failed to create rack: $e');
    }
  }

  @override
  Future<void> deleteRack(String id) async {
    try {
      await _supabase.rpc('delete_rack_safe', params: {'p_rack_id': id});
      try {
        await _sync.refreshRacks();
        await _sync.refreshBuckets();
      } catch (e) {
        // Log but ignore sync errors here
        debugPrint('Warning: Rack deleted but failed to sync: $e');
      }
    } catch (e) {
      throw Exception('Failed to delete rack: $e');
    }
  }

  @override
  Future<void> deleteBucket(String id) async {
    try {
      await _supabase.rpc('delete_bucket_safe', params: {'p_bucket_id': id});
      try {
        await _sync.refreshBuckets();
      } catch (e) {
        // Log but ignore sync errors here
        debugPrint('Warning: Bucket deleted but failed to sync: $e');
      }
    } catch (e) {
      throw Exception('Failed to delete bucket: $e');
    }
  }

  @override
  Future<Bucket> addBucket(String rackId) async {
    try {
      // Simply insert with rack_id, trigger handles code generation
      final response = await _supabase.from('buckets').insert({
        'rack_id': rackId,
      }).select();

      if (response.isEmpty) {
        throw Exception('Failed to add bucket');
      }

      try {
        await _sync.refreshBuckets();
      } catch (e) {
        // Log but ignore sync errors here
        debugPrint('Warning: Bucket added but failed to sync: $e');
      }

      final bucketId = response[0]['id'] as String;
      final bucketModel = await _isar.bucketModels
          .filter()
          .remoteIdEqualTo(bucketId)
          .findFirst();

      return bucketFromIsar(bucketModel!);
    } catch (e) {
      throw Exception('Failed to add bucket: $e');
    }
  }

  @override
  Stream<List<RackWithBuckets>> watchAll() {
    return StreamGroup.merge([
      Stream.value(null),
      _isar.rackModels.watchLazy(),
      _isar.bucketModels.watchLazy(),
    ]).asyncMap((_) => getAll());
  }
}
