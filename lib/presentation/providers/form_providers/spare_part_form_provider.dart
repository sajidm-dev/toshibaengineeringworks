import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:tew/core/utils/form_status.dart';
import 'package:tew/domain/entities/spare_part.dart';
import 'package:tew/domain/entities/spare_part_with_stock.dart';
import 'package:tew/domain/repositories/spare_part_repository.dart';
import 'package:tew/presentation/providers/connectivity_provider.dart';
import 'package:uuid/uuid.dart';

class SparePartFormProvider extends ChangeNotifier {
  final SparePartRepository _repo;
  final ConnectivityProvider _connectivity;

  SparePartFormProvider(this._repo, this._connectivity);

  FormStatus status = FormStatus.idle;
  FormError? error;

  String? name;
  String? description;
  String? serialNumber;
  int lowLimit = 0;
  String? bucketId;
  File? imageFile;
  String? existingImageUrl;

  void setName(String v) {
    name = v;
    notifyListeners();
  }

  void setDescription(String v) {
    description = v;
    notifyListeners();
  }

  void setSerialNumber(String v) {
    serialNumber = v;
    notifyListeners();
  }

  void setLowLimit(int v) {
    lowLimit = v;
    notifyListeners();
  }

  void setBucketId(String? v) {
    bucketId = v;
    notifyListeners();
  }

  Future<void> pickImage() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        imageFile = File(result.files.single.path!);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  void setImageFile(File? file) {
    imageFile = file;
    notifyListeners();
  }

  void initForUpdate(SparePartWithStock partWithStock) {
    final part = partWithStock.sparePart;
    name = part.name;
    description = part.description;
    serialNumber = part.serialNumber;
    lowLimit = part.lowLimit;
    bucketId = part.bucketId;
    existingImageUrl = part.imageUrl;
    imageFile = null;
    status = FormStatus.idle;
    error = null;
    notifyListeners();
  }

  void reset() {
    name = null;
    description = null;
    serialNumber = null;
    lowLimit = 0;
    bucketId = null;
    existingImageUrl = null;
    imageFile = null;
    status = FormStatus.idle;
    error = null;
    notifyListeners();
  }

  bool _isOffline() {
    if (!_connectivity.isOnline) {
      status = FormStatus.error;
      error = FormError(
        'You are offline. Please reconnect to perform actions.',
      );
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<SparePartWithStock?> submitCreate() async {
    if (_isOffline()) {
      status = FormStatus.error;
      error = FormError(
        'You are offline. Please reconnect to perform actions.',
      );
      notifyListeners();
      return null;
    }
    status = FormStatus.submitting;
    error = null;
    notifyListeners();

    try {
      final uuid = Uuid();
      final part = SparePartWithStock(
        sparePart: SparePart(
          id: uuid.v4(),
          name: name,
          description: description,
          serialNumber: serialNumber,
          lowLimit: lowLimit,
          bucketId: bucketId,
        ),
        quantity: 0, // Ignored by repo create
      );

      final created = await _repo.create(part, imageFile: imageFile);
      status = FormStatus.success;
      notifyListeners();
      return created;
    } catch (e) {
      status = FormStatus.error;
      error = FormError('Failed to create spare part', e);
      notifyListeners();
      return null;
    }
  }

  Future<SparePartWithStock?> submitUpdate(String id) async {
    if (_isOffline()) {
      status = FormStatus.error;
      error = FormError(
        'You are offline. Please reconnect to perform actions.',
      );
      notifyListeners();
      return null;
    }
    status = FormStatus.submitting;
    error = null;
    notifyListeners();

    try {
      final part = SparePartWithStock(
        sparePart: SparePart(
          id: id,
          name: name,
          description: description,
          serialNumber: serialNumber,
          lowLimit: lowLimit,
          bucketId: bucketId,
          imageUrl: existingImageUrl, // Use the stored URL
        ),
        quantity: 0,
      );

      final updated = await _repo.update(part, imageFile: imageFile);
      status = FormStatus.success;
      notifyListeners();
      return updated;
    } catch (e) {
      status = FormStatus.error;
      error = FormError('Failed to update spare part', e);
      notifyListeners();
      return null;
    }
  }

  Future<bool> delete(String id) async {
    if (_isOffline()) {
      status = FormStatus.error;
      error = FormError(
        'You are offline. Please reconnect to perform actions.',
      );
      notifyListeners();
      return false;
    }
    status = FormStatus.submitting;
    error = null;
    notifyListeners();

    try {
      await _repo.delete(id);
      status = FormStatus.success;
      notifyListeners();
      return true;
    } catch (e) {
      status = FormStatus.error;
      error = FormError(
        'Failed to delete spare part. Data might be in use.',
        e,
      );
      notifyListeners();
      return false;
    }
  }
}
