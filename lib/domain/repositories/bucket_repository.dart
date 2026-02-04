import 'package:tew/domain/entities/bucket.dart';

abstract class BucketRepository {
  Future<List<Bucket>> getAll();
  Future<Bucket?> getById(String id);
  Future<Bucket> create(Bucket bucket);
  Future<Bucket> update(Bucket bucket);
  Future<void> delete(String id); // calls delete_bucket_safe RPC

  Stream<List<Bucket>> watchAll();
}
