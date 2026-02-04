import 'package:tew/domain/entities/bucket.dart';
import 'package:tew/domain/entities/spare_part.dart';

class SparePartWithStock {
  final SparePart sparePart;
  final int quantity; // derived
  final Bucket? bucket; // contains code

  const SparePartWithStock({
    required this.sparePart,
    required this.quantity,
    this.bucket,
  });
}
