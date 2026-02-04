import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:tew/core/services/sync_service.dart';
import 'package:tew/core/utils/data_source.dart';
import 'package:tew/data/repositories/department_repository_impl.dart';
import 'package:tew/data/repositories/supplier_repository_impl.dart';
import 'package:tew/data/repositories/machine_repository_impl.dart';
import 'package:tew/data/repositories/rack_repository_impl.dart';
import 'package:tew/data/repositories/spare_part_repository_impl.dart';
import 'package:tew/data/repositories/invoice_repository_impl.dart';
import 'package:tew/data/repositories/issuance_repository_impl.dart';
import 'package:tew/data/repositories/dashboard_repository_impl.dart';
import 'package:tew/presentation/providers/data_providers/dashboard_provider.dart';

import 'package:tew/presentation/providers/auth_provider.dart';
import 'package:tew/presentation/providers/connectivity_provider.dart';
import 'package:tew/presentation/providers/sync_provider.dart';

import 'package:tew/presentation/providers/data_providers/department_provider.dart';
import 'package:tew/presentation/providers/data_providers/suppleir_provider.dart';
import 'package:tew/presentation/providers/data_providers/machine_provider.dart';
import 'package:tew/presentation/providers/data_providers/rack_provider.dart';
import 'package:tew/presentation/providers/data_providers/spare_part_provider.dart';
import 'package:tew/presentation/providers/data_providers/invoice_provider.dart';
import 'package:tew/presentation/providers/data_providers/issuance_provider.dart';

import 'package:tew/presentation/providers/form_providers/department_form_provider.dart';
import 'package:tew/presentation/providers/form_providers/supplier_form_provider.dart';
import 'package:tew/presentation/providers/form_providers/machine_form_provider.dart';
import 'package:tew/presentation/providers/form_providers/rack_form_provider.dart';
import 'package:tew/presentation/providers/form_providers/spare_part_form_provider.dart';
import 'package:tew/presentation/providers/form_providers/invoice_form_provider.dart';
import 'package:tew/presentation/providers/form_providers/issuance_form_provider.dart';

import 'package:tew/data/repositories/bucket_repository_impl.dart';
import 'package:tew/presentation/providers/data_providers/bucket_provider.dart';

import 'package:tew/presentation/providers/theme_provider.dart';
import 'package:tew/presentation/providers/view_provider.dart';

List<SingleChildWidget> getProviders() {
  // Repos
  final deptRepo = DepartmentRepositoryImpl();
  final suppRepo = SupplierRepositoryImpl();
  final machRepo = MachineRepositoryImpl();
  final rackRepo = RackRepositoryImpl();
  final partRepo = SparePartRepositoryImpl();
  final bucketRepo = BucketRepositoryImpl();
  final invRepo = InvoiceRepositoryImpl();
  final issRepo = IssuanceRepositoryImpl();
  final dashRepo = DashboardRepositoryImpl();

  return [
    ChangeNotifierProvider(create: (_) => ThemeProvider()),
    ChangeNotifierProvider(create: (_) => ViewProvider()),
    ChangeNotifierProvider(create: (_) => ConnectivityProvider()),
    ChangeNotifierProvider(create: (_) => AuthProvider(DataSource.supabase)),
    ChangeNotifierProvider(
      create: (context) => SyncProvider(
        context.read<ConnectivityProvider>(),
        context.read<AuthProvider>(),
        SyncService(),
      ),
    ),
    // Data Providers
    ChangeNotifierProvider(create: (_) => DepartmentProvider(deptRepo)),
    ChangeNotifierProvider(create: (_) => SupplierProvider(suppRepo)),
    ChangeNotifierProvider(create: (_) => MachineProvider(machRepo)),
    ChangeNotifierProvider(create: (_) => RackProvider(rackRepo)),
    ChangeNotifierProvider(create: (_) => SparePartProvider(partRepo)),
    ChangeNotifierProvider(create: (_) => BucketProvider(bucketRepo)),
    ChangeNotifierProvider(create: (_) => InvoiceProvider(invRepo)),
    ChangeNotifierProvider(create: (_) => IssuanceProvider(issRepo)),
    ChangeNotifierProvider(
      create: (context) => DashboardProvider(
        repository: dashRepo,
        sparePartProvider: context.read<SparePartProvider>(),
      ),
    ),
    // Form Providers
    ChangeNotifierProvider(
      create: (context) => DepartmentFormProvider(
        deptRepo,
        context.read<ConnectivityProvider>(),
      ),
    ),
    ChangeNotifierProvider(
      create: (context) =>
          SupplierFormProvider(suppRepo, context.read<ConnectivityProvider>()),
    ),
    ChangeNotifierProvider(
      create: (context) =>
          MachineFormProvider(machRepo, context.read<ConnectivityProvider>()),
    ),
    ChangeNotifierProvider(
      create: (context) =>
          RackFormProvider(rackRepo, context.read<ConnectivityProvider>()),
    ),
    ChangeNotifierProvider(
      create: (context) =>
          SparePartFormProvider(partRepo, context.read<ConnectivityProvider>()),
    ),
    ChangeNotifierProvider(
      create: (context) =>
          InvoiceFormProvider(invRepo, context.read<ConnectivityProvider>()),
    ),
    ChangeNotifierProvider(
      create: (context) =>
          IssuanceFormProvider(issRepo, context.read<ConnectivityProvider>()),
    ),
  ];
}
