import 'package:tew/domain/entities/supplier.dart';

abstract class SupplierRepository {
  Future<List<Supplier>> getAll();
  Future<Supplier?> getById(String id);
  Future<Supplier> create(Supplier supplier);
  Future<Supplier> update(Supplier supplier);
  Future<void> delete(String id); // calls delete_supplier_safe RPC

  Stream<List<Supplier>> watchAll();
}
