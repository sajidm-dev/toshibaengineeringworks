import 'dart:io';

import 'package:tew/domain/entities/spare_part_with_stock.dart';

abstract class SparePartRepository {
  Future<List<SparePartWithStock>> getAll();

  Future<SparePartWithStock?> getById(String id);

  /// imageFile may be null → do NOT upload
  Future<SparePartWithStock> create(SparePartWithStock part, {File? imageFile});

  Future<SparePartWithStock> update(SparePartWithStock part, {File? imageFile});

  /// Calls delete_spare_part_safe RPC
  Future<void> delete(String id);

  Stream<List<SparePartWithStock>> watchAll();
}
