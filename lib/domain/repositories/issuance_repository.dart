import 'package:tew/domain/entities/issuance_details.dart';

abstract class IssuanceRepository {
  Future<List<IssuanceDetails>> getAll();

  Future<IssuanceDetails> getById(String id);

  Future<IssuanceDetails> create(IssuanceDetails issuance);

  /// Safe delete (stock restored)
  Future<void> delete(String id);

  Stream<List<IssuanceDetails>> watchAll();
}
