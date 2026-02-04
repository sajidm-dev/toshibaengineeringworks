import 'dart:async';
import 'package:flutter/material.dart';
import 'package:tew/domain/entities/supplier.dart';
import 'package:tew/domain/repositories/supplier_repository.dart';

class SupplierProvider extends ChangeNotifier {
  final SupplierRepository repository;
  StreamSubscription? _sub;

  SupplierProvider(this.repository) {
    _init();
  }

  List<Supplier> _suppliers = [];
  bool _isLoading = true;
  String _searchQuery = '';

  List<Supplier> get suppliers => _suppliers;
  bool get isLoading => _isLoading;

  List<Supplier> get filteredSuppliers {
    if (_searchQuery.isEmpty) return _suppliers;
    return _suppliers.where((s) {
      return s.name?.toLowerCase().contains(_searchQuery) ?? false;
    }).toList();
  }

  void setSearch(String query) {
    _searchQuery = query.toLowerCase();
    notifyListeners();
  }

  void _init() {
    _sub = repository.watchAll().listen((data) {
      _suppliers = data;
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
