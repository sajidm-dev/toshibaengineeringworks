import 'package:tew/domain/entities/rack_with_buckets.dart';
import 'package:tew/domain/entities/bucket.dart';

abstract class RackRepository {
  Future<List<RackWithBuckets>> getAll();
  Future<RackWithBuckets?> getById(String id);

  /// Create rack with `bucketCount` buckets via RPC
  Future<RackWithBuckets> create(int bucketCount);

  /// Delete rack via RPC
  Future<void> deleteRack(String id);

  /// Delete a bucket via RPC
  Future<void> deleteBucket(String id);

  /// Add a bucket to a rack (just insert with rackId)
  Future<Bucket> addBucket(String rackId);

  Stream<List<RackWithBuckets>> watchAll();
}
