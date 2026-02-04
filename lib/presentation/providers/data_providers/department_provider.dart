import 'dart:async';
import 'package:flutter/material.dart';
import 'package:tew/domain/entities/department.dart';
import 'package:tew/domain/repositories/department_repository.dart';

class DepartmentProvider extends ChangeNotifier {
  final DepartmentRepository repository;
  StreamSubscription? _sub;

  DepartmentProvider(this.repository) {
    _init();
  }

  List<Department> _departments = [];
  bool _isLoading = true;
  String _searchQuery = '';

  List<Department> get departments => _departments;
  bool get isLoading => _isLoading;

  List<Department> get filteredDepartments {
    if (_searchQuery.isEmpty) return _departments;
    return _departments.where((d) {
      return d.name?.toLowerCase().contains(_searchQuery) ?? false;
    }).toList();
  }

  void setSearch(String query) {
    _searchQuery = query.toLowerCase();
    notifyListeners();
  }

  void _init() {
    _sub = repository.watchAll().listen((data) {
      _departments = data;
      _isLoading = false;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
