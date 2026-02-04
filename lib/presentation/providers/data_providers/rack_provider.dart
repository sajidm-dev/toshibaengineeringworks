import 'dart:async';
import 'package:flutter/material.dart';
import 'package:tew/domain/entities/rack_with_buckets.dart';
import 'package:tew/domain/repositories/rack_repository.dart';

class RackProvider extends ChangeNotifier {
  final RackRepository repository;
  StreamSubscription? _sub;

  RackProvider(this.repository) {
    _init();
  }

  List<RackWithBuckets> _racks = [];
  bool _isLoading = true;

  List<RackWithBuckets> get racks => _racks;
  bool get isLoading => _isLoading;

  void _init() {
    _sub = repository.watchAll().listen((data) {
      _racks = data;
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
