import 'dart:async';
import 'package:flutter/material.dart';
import 'package:tew/domain/entities/bucket.dart';
import 'package:tew/domain/repositories/bucket_repository.dart';

class BucketProvider extends ChangeNotifier {
  final BucketRepository repository;
  StreamSubscription? _sub;

  BucketProvider(this.repository) {
    _init();
  }

  List<Bucket> _buckets = [];
  bool _isLoading = true;

  List<Bucket> get buckets => _buckets;
  bool get isLoading => _isLoading;

  void _init() {
    _sub = repository.watchAll().listen((data) {
      _buckets = data;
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
