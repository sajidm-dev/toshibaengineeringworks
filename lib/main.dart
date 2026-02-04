import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:tew/core/utils/data_source.dart';
import 'package:tew/presentation/providers/auth_provider.dart';
import 'package:tew/presentation/providers/sync_provider.dart';
import 'package:tew/presentation/providers/connectivity_provider.dart';
import 'package:tew/presentation/providers/theme_provider.dart';
import 'package:tew/presentation/screens/home_shell.dart';
import 'package:tew/presentation/screens/login_screen.dart';
import 'package:tew/presentation/screens/splash_screen.dart';
import 'package:tew/presentation/widgets/custom_title_bar.dart';

import 'package:tew/presentation/providers/providers.dart';
import 'package:tew/core/theme/app_theme.dart';

import 'package:bitsdojo_window/bitsdojo_window.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1️⃣ Initialize Supabase + Isar
  await DataSource.init(
    supabaseUrl: 'https://smwstrrignmozaysfrry.supabase.co',
    supabaseAnonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InNtd3N0cnJpZ25tb3pheXNmcnJ5Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njg1NTE3NzQsImV4cCI6MjA4NDEyNzc3NH0.wmwavLZynhHNwAQtSGLBlw1Dj81EwPAOt8eLJ3OMfcc',
  );

  runApp(MultiProvider(providers: getProviders(), child: const MyApp()));

  doWhenWindowReady(() {
    appWindow.minSize = const Size(800, 500);
    appWindow.alignment = Alignment.center;
    appWindow.title = "Toshiba Engineering Works";
    appWindow.maximize();
    appWindow.show();
  });
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (context, state) => const RootGate()),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final theme = AppTheme.getTheme(themeProvider.mode);

    return MaterialApp.router(
      routerConfig: _router,
      theme: theme,
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        // This is the absolute root of the app.
        // We MUST ensure it has the correct background color
        // so that any gap during router initialization is not white.
        return Material(
          color: theme.scaffoldBackgroundColor,
          child: WindowBorder(
            color: Colors.transparent,
            width: 0,
            child: Column(
              children: [
                const CustomTitleBar(),
                Expanded(child: child ?? const SplashScreen()),
              ],
            ),
          ),
        );
      },
    );
  }
}

class RootGate extends StatelessWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final connectivity = context.watch<ConnectivityProvider>();
    final sync = context.watch<SyncProvider>();

    debugPrint(
      '[RootGate] Build - Auth: ${auth.status}, ConnInit: ${connectivity.isInitialized}, Online: ${connectivity.isOnline}, SyncComp: ${sync.isInitialSyncCompleted}, SyncState: ${sync.state}',
    );

    // 1️⃣ ALWAYS show HomeShell immediately if authenticated.
    // Connectivity checks and initial sync will happen via the HomeShell overlays.
    if (auth.status == AuthStatus.authenticated) {
      return const HomeShell();
    }

    // 2️⃣ Splash ONLY while auth is initializing or if we don't know auth status yet
    if (auth.status == AuthStatus.initializing) {
      return const SplashScreen();
    }

    // 3️⃣ Login if expressly unauthenticated
    if (auth.status == AuthStatus.unauthenticated) {
      return const LoginScreen();
    }

    // Fallback splash
    return const SplashScreen();
  }
}
