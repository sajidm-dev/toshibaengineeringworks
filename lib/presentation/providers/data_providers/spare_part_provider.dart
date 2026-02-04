import 'dart:async';
import 'package:flutter/material.dart';
import 'package:tew/domain/entities/spare_part_with_stock.dart';
import 'package:tew/domain/repositories/spare_part_repository.dart';

class SparePartProvider extends ChangeNotifier {
  final SparePartRepository repository;
  StreamSubscription? _sub;

  SparePartProvider(this.repository) {
    _init();
  }

  List<SparePartWithStock> _parts = [];
  bool _isLoading = true;
  String _searchQuery = '';

  List<SparePartWithStock> get parts => _parts;
  bool get isLoading => _isLoading;

  List<SparePartWithStock> get filteredParts {
    if (_searchQuery.isEmpty) return _parts;
    return _parts.where((p) {
      return p.sparePart.name?.toLowerCase().contains(_searchQuery) ?? false;
    }).toList();
  }

  void setSearch(String query) {
    _searchQuery = query.toLowerCase();
    notifyListeners();
  }

  void _init() {
    _sub = repository.watchAll().listen((data) {
      _parts = data;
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
