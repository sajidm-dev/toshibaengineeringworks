import 'package:tew/domain/entities/department.dart';

abstract class DepartmentRepository {
  Future<List<Department>> getAll();
  Future<Department?> getById(String id);
  Future<Department> create(Department department);
  Future<Department> update(Department department);
  Future<void> delete(String id); // calls delete_department_safe RPC
  
  Stream<List<Department>> watchAll();
}
