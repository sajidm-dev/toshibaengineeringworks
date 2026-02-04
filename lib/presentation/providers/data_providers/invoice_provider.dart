import 'dart:async';
import 'package:flutter/material.dart';
import 'package:tew/domain/entities/invoice_details.dart';
import 'package:tew/domain/entities/spare_part.dart';
import 'package:tew/domain/entities/supplier.dart';
import 'package:tew/domain/repositories/invoice_repository.dart';

class InvoiceProvider extends ChangeNotifier {
  final InvoiceRepository repository;
  StreamSubscription? _sub;

  InvoiceProvider(this.repository) {
    _init();
  }

  List<InvoiceDetails> _invoices = [];
  bool _isLoading = true;

  // Filter State
  Supplier? _selectedSupplier;
  SparePart? _selectedPart;
  DateTime? _selectedDate;

  Supplier? get selectedSupplier => _selectedSupplier;
  SparePart? get selectedPart => _selectedPart;
  DateTime? get selectedDate => _selectedDate;

  List<InvoiceDetails> get invoices => _invoices;
  bool get isLoading => _isLoading;

  List<InvoiceDetails> get filteredInvoices {
    return _invoices.where((inv) {
      // Supplier Filter
      if (_selectedSupplier != null && inv.supplier.id != _selectedSupplier!.id) {
        return false;
      }

      // Date Filter
      if (_selectedDate != null) {
        final date = inv.invoice.insertedAt;
        if (date == null) return false;
        if (date.year != _selectedDate!.year ||
            date.month != _selectedDate!.month ||
            date.day != _selectedDate!.day) {
          return false;
        }
      }

      // Part Filter
      if (_selectedPart != null) {
        final matches = inv.items.any((item) => item.sparePart.id == _selectedPart!.id);
        if (!matches) return false;
      }

      return true;
    }).toList();
  }

  void setSupplier(Supplier? s) {
    _selectedSupplier = s;
    notifyListeners();
  }

  void setPart(SparePart? p) {
    _selectedPart = p;
    notifyListeners();
  }

  void setDate(DateTime? d) {
    _selectedDate = d;
    notifyListeners();
  }

  void clearFilters() {
    _selectedSupplier = null;
    _selectedPart = null;
    _selectedDate = null;
    notifyListeners();
  }

  void _init() {
    _sub = repository.watchAll().listen((data) {
      _invoices = data;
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
