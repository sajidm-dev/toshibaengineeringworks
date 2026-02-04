import 'package:tew/data/models/department_model.dart';
import 'package:tew/domain/entities/department.dart';

DepartmentModel departmentFromJson(Map<String, dynamic> json) {
  return DepartmentModel()
    ..remoteId = json['id'] as String
    ..name = json['name'] as String?
    ..description = json['description'] as String?
    ..headName = json['head_name'] as String?
    ..contact = json['contact'] as String?
    ..insertedAt = json['inserted_at'] != null
        ? DateTime.parse(json['inserted_at'])
        : null
    ..updatedAt = json['updated_at'] != null
        ? DateTime.parse(json['updated_at'])
        : null;
}

Department departmentFromIsar(DepartmentModel model) {
  return Department(
    id: model.remoteId,
    name: model.name,
    description: model.description,
    headName: model.headName,
    contact: model.contact,
    insertedAt: model.insertedAt,
    updatedAt: model.updatedAt,
  );
}

Map<String, dynamic> departmentToJson(Department dept) {
  return {
    'id': dept.id.isEmpty ? null : dept.id,
    'name': dept.name,
    'description': dept.description,
    'head_name': dept.headName,
    'contact': dept.contact,
  };
}
