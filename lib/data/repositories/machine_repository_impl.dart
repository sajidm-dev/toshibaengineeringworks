// machine_repository_impl.dart
import 'package:flutter/foundation.dart';
import 'package:isar/isar.dart';
import 'package:tew/domain/entities/machine.dart';
import 'package:tew/data/models/machine_model.dart';
import 'package:tew/data/mapper/machine_mapper.dart';
import 'package:tew/domain/repositories/machine_repository.dart';
import 'package:tew/core/utils/data_source.dart';
import 'package:tew/core/services/sync_service.dart';

class MachineRepositoryImpl implements MachineRepository {
  final _isar = DataSource.isar;
  final _supabase = DataSource.supabase;
  final SyncService _syncService = SyncService();

  @override
  Future<List<Machine>> getAll() async {
    final machines = await _isar.machineModels.where().findAll();
    machines.sort((a, b) =>
        (b.insertedAt ?? DateTime(0)).compareTo(a.insertedAt ?? DateTime(0)));
    return machines.map(machineFromIsar).toList();
  }

  @override
  Future<Machine?> getById(String id) async {
    final model = await _isar.machineModels
        .filter()
        .remoteIdEqualTo(id)
        .findFirst();
    return model != null ? machineFromIsar(model) : null;
  }

  @override
  Future<Machine> create(Machine machine) async {
    try {
      await _supabase.from('machines').insert(machineToJson(machine));

      try {
        await _syncService.refreshMachines();
      } catch (e) {
        // Log but ignore sync errors here
        debugPrint('Warning: Machine created but failed to sync: $e');
      }
      return (await getById(machine.id))!;
    } catch (e) {
      throw Exception('Failed to create machine: $e');
    }
  }

  @override
  Future<Machine> update(Machine machine) async {
    try {
      await _supabase
          .from('machines')
          .update(machineToJson(machine))
          .eq('id', machine.id);

      try {
        await _syncService.refreshMachines();
      } catch (e) {
        // Log but ignore sync errors here
        debugPrint('Warning: Machine updated but failed to sync: $e');
      }
      return (await getById(machine.id))!;
    } catch (e) {
      throw Exception('Failed to update machine: $e');
    }
  }

  @override
  Future<void> delete(String id) async {
    try {
      await _supabase.rpc('delete_machine_safe', params: {'p_machine_id': id});

      try {
        await _syncService.refreshMachines();
      } catch (e) {
        // Log but ignore sync errors here
        debugPrint('Warning: Machine deleted but failed to sync: $e');
      }
    } catch (e) {
      throw Exception('Failed to delete machine: $e');
    }
  }

  @override
  Stream<List<Machine>> watchAll() {
    return _isar.machineModels
        .where()
        .watch(fireImmediately: true)
        .map((models) => models.map(machineFromIsar).toList());
  }
}
