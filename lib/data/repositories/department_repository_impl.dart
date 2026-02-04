// department_repository_impl.dart
import 'package:flutter/foundation.dart';
import 'package:isar/isar.dart';
import 'package:tew/domain/entities/department.dart';
import 'package:tew/data/models/department_model.dart';
import 'package:tew/data/mapper/department_mapper.dart';
import 'package:tew/domain/repositories/department_repository.dart';
import 'package:tew/core/utils/data_source.dart';
import 'package:tew/core/services/sync_service.dart';

class DepartmentRepositoryImpl implements DepartmentRepository {
  final _isar = DataSource.isar;
  final _supabase = DataSource.supabase;
  final SyncService _syncService = SyncService();

  @override
  Future<List<Department>> getAll() async {
    final list = await _isar.departmentModels.where().findAll();
    list.sort((a, b) =>
        (b.insertedAt ?? DateTime(0)).compareTo(a.insertedAt ?? DateTime(0)));
    return list.map(departmentFromIsar).toList();
  }

  @override
  Future<Department?> getById(String id) async {
    final model = await _isar.departmentModels
        .filter()
        .remoteIdEqualTo(id)
        .findFirst();
    return model != null ? departmentFromIsar(model) : null;
  }

  @override
  Future<Department> create(Department dept) async {
    try {
      await _supabase.from('departments').insert(departmentToJson(dept));

      try {
        await _syncService.refreshDepartments();
      } catch (e) {
        // Log but ignore sync errors here
        debugPrint('Warning: Department created but failed to sync: $e');
      }
      return (await getById(dept.id))!;
    } catch (e) {
      throw Exception('Failed to create department: $e');
    }
  }

  @override
  Future<Department> update(Department dept) async {
    try {
      await _supabase
          .from('departments')
          .update(departmentToJson(dept))
          .eq('id', dept.id);

      try {
        await _syncService.refreshDepartments();
      } catch (e) {
        // Log but ignore sync errors here
        debugPrint('Warning: Department updated but failed to sync: $e');
      }
      return (await getById(dept.id))!;
    } catch (e) {
      throw Exception('Failed to update department: $e');
    }
  }

  @override
  Future<void> delete(String id) async {
    try {
      await _supabase.rpc(
        'delete_department_safe',
        params: {'p_department_id': id},
      );

      try {
        await _syncService.refreshDepartments();
      } catch (e) {
        // Log but ignore sync errors here
        debugPrint('Warning: Department deleted but failed to sync: $e');
      }
    } catch (e) {
      throw Exception('Failed to delete department: $e');
    }
  }

  @override
  Stream<List<Department>> watchAll() {
    return _isar.departmentModels
        .where()
        .watch(fireImmediately: true)
        .map((models) => models.map(departmentFromIsar).toList());
  }
}
