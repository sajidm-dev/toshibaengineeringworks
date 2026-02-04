import 'package:tew/domain/entities/machine.dart';

abstract class MachineRepository {
  Future<List<Machine>> getAll();
  Future<Machine?> getById(String id);
  Future<Machine> create(Machine machine);
  Future<Machine> update(Machine machine);
  Future<void> delete(String id); // calls delete_machine_safe RPC

  Stream<List<Machine>> watchAll();
}
