import 'package:tew/data/models/machine_model.dart';
import 'package:tew/domain/entities/machine.dart';

MachineModel machineFromJson(Map<String, dynamic> json) {
  return MachineModel()
    ..remoteId = json['id'] as String
    ..name = json['name'] as String?
    ..description = json['description'] as String?
    ..insertedAt = json['inserted_at'] != null
        ? DateTime.parse(json['inserted_at'])
        : null
    ..updatedAt = json['updated_at'] != null
        ? DateTime.parse(json['updated_at'])
        : null;
}

Machine machineFromIsar(MachineModel model) {
  return Machine(
    id: model.remoteId,
    name: model.name,
    description: model.description,
    insertedAt: model.insertedAt,
    updatedAt: model.updatedAt,
  );
}

Map<String, dynamic> machineToJson(Machine machine) {
  return {
    'id': machine.id.isEmpty ? null : machine.id,
    'name': machine.name,
    'description': machine.description,
  };
}
