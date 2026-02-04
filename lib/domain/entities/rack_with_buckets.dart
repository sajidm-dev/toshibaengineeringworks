import 'package:tew/domain/entities/bucket.dart';
import 'package:tew/domain/entities/rack.dart';

class RackWithBuckets {
  final Rack rack;
  final List<Bucket> buckets;

  const RackWithBuckets({required this.rack, required this.buckets});
}
