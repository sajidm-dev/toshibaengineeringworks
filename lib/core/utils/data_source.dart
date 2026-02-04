import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Import all your Isar models
import 'package:tew/data/models/department_model.dart';
import 'package:tew/data/models/invoice_model.dart';
import 'package:tew/data/models/invoice_item_model.dart';
import 'package:tew/data/models/issuance_model.dart';
import 'package:tew/data/models/issuance_item_model.dart';
import 'package:tew/data/models/machine_model.dart';
import 'package:tew/data/models/stock_movement_model.dart';
import 'package:tew/data/models/supplier_model.dart';
import 'package:tew/data/models/rack_model.dart';
import 'package:tew/data/models/bucket_model.dart';
import 'package:tew/data/models/spare_part_model.dart';

class DataSource {
  static Isar? _isar;
  static Supabase? _supabase;

  /// Initialize Isar and Supabase
  static Future<void> init({
    required String supabaseUrl,
    required String supabaseAnonKey,
  }) async {
    // Initialize Supabase
    _supabase = await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
    final dir = await getApplicationSupportDirectory();
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    // Open Isar database with all collections
    _isar ??= await Isar.open(
      [
        DepartmentModelSchema,
        SupplierModelSchema,
        MachineModelSchema,
        InvoiceModelSchema,
        InvoiceItemModelSchema,
        IssuanceModelSchema,
        IssuanceItemModelSchema,
        StockMovementModelSchema,
        RackModelSchema,
        BucketModelSchema,
        SparePartModelSchema,
      ],
      inspector: true, // optional: enables Isar Inspector
      directory: dir.path, // default directory
    );
  }

  static Isar get isar {
    if (_isar == null) {
      throw Exception("Isar not initialized. Call init() first.");
    }
    return _isar!;
  }

  static SupabaseClient get supabase {
    if (_supabase == null) {
      throw Exception("Supabase not initialized. Call init() first.");
    }
    return _supabase!.client;
  }
}
