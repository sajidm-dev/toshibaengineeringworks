import 'package:flutter/material.dart';
import 'package:tew/core/theme/app_theme.dart';
import 'package:tew/presentation/providers/connectivity_provider.dart';
import 'package:tew/presentation/providers/sync_provider.dart';
import 'package:tew/presentation/providers/theme_provider.dart';
import 'package:tew/presentation/providers/view_provider.dart'; // Import ViewProvider
import 'package:tew/presentation/screens/initial_sync_error_screen.dart';
import 'package:tew/presentation/screens/initial_sync_screen.dart';
import 'package:tew/presentation/widgets/status_overlay.dart';
import 'package:provider/provider.dart';
import 'dart:async';

import 'package:tew/presentation/screens/dashboard_screen.dart';
import 'package:tew/presentation/screens/crud/department_screen.dart';
import 'package:tew/presentation/screens/crud/machine_screen.dart';
import 'package:tew/presentation/screens/crud/spare_part_screen.dart';
import 'package:tew/presentation/screens/crud/supplier_screen.dart';
import 'package:tew/presentation/screens/crud/invoice_screen.dart';
import 'package:tew/presentation/screens/crud/issuance_screen.dart';
import 'package:tew/presentation/screens/crud/rack_screen.dart';
import 'package:tew/presentation/screens/settings_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  // _selectedIndex is now handled by ViewProvider
  bool _isExpanded = true;
  bool _showOfflineToast = false;
  bool _dismissedSync = false;
  Timer? _onlineTimer;

  bool _previouslyOffline = false;
  SyncState? _lastSyncState;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return; // Prevent crash if unmounted

      final connectivity = context.read<ConnectivityProvider>();
      final sync = context.read<SyncProvider>();

      // If we are offline at start/login, we mark home entered immediately
      // so we don't block the user.
      if (!connectivity.isOnline) {
        sync.markHomeEntered();
      }

      _previouslyOffline = !connectivity.isOnline;
      if (_previouslyOffline) {
        _showOfflineToast = true;
      }
    });
  }

  @override
  void dispose() {
    _onlineTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final connectivity = context.watch<ConnectivityProvider>();
    final sync = context.watch<SyncProvider>();
    final viewProvider = context
        .watch<ViewProvider>(); // Watch navigation state

    debugPrint(
      '[HomeShell] Building. SyncState: ${sync.state}, isInitialSyncCompleted: ${sync.isInitialSyncCompleted}',
    );

    // Reset sync dismissal if state changes - doing this safely via PostFrameCallback if needed,
    // but for simple non-setState mutations we can just track them or better yet, avoid them in build.
    if (sync.state != _lastSyncState) {
      _lastSyncState = sync.state;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _dismissedSync = false);
      });
    }

    // Detect connectivity changes safely
    if (connectivity.isOnline && _previouslyOffline) {
      _previouslyOffline = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _showOfflineToast = false);
      });
    } else if (!connectivity.isOnline && !_previouslyOffline) {
      _previouslyOffline = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _showOfflineToast = true);
      });
    }

    return Scaffold(
      backgroundColor: Theme.of(
        context,
      ).scaffoldBackgroundColor, // Explicit background color
      body: Stack(
        children: [
          Row(
            children: [
              // Sidebar
              _buildSidebar(viewProvider),
              // Main Content
              Expanded(
                child: Container(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  child: _buildMainContent(viewProvider.selectedIndex),
                ),
              ),
            ],
          ),

          // 🛑 FULL SCREEN BLOCKER for INITIAL SYNC
          // We show this inside HomeShell so that we enter HomeShell immediately
          // (avoiding blank splash screen flicker) but still block UI if sync is needed.
          if (sync.state == SyncState.initialSyncing)
            const Positioned.fill(child: InitialSyncScreen()),

          if (sync.state == SyncState.error && !sync.isInitialSyncCompleted)
            Positioned.fill(
              child: InitialSyncErrorScreen(
                errorMessage: sync.error!,
                onRetry: sync.initialSync,
              ),
            ),

          // Top Right Overlays (Background Sync)
          Positioned(
            top: 24,
            right: 24,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 300),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Only show background sync overlay if we are NOT in full-screen initial sync
                  if (sync.state == SyncState.syncing && !_dismissedSync)
                    StatusOverlay(
                      message: "Synchronizing...",
                      type: OverlayType.info,
                      isLoading: true,
                      onDismiss: () => setState(() => _dismissedSync = true),
                    ),
                  if (sync.state == SyncState.error &&
                      sync.error != null &&
                      sync.isInitialSyncCompleted && // Only background errors here
                      !_dismissedSync)
                    StatusOverlay(
                      message: "Sync failed",
                      type: OverlayType.error,
                      onDismiss: () => setState(() => _dismissedSync = true),
                    ),
                  // Stack toasts but ensure they render top-down
                  if (_showOfflineToast)
                    StatusOverlay(
                      message: "Device is offline",
                      type: OverlayType.error,
                      onDismiss: () =>
                          setState(() => _showOfflineToast = false),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar(ViewProvider viewProvider) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOutBack,
      width: _isExpanded ? 240 : 88, // Slightly wider for larger font
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: const Border(right: BorderSide(color: Colors.white10)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 24),
          _sidebarToggle(),
          const SizedBox(height: 32),
          _sidebarItem(Icons.grid_view_rounded, "Overview", 0, viewProvider),
          _sidebarItem(
            Icons.inventory_2_rounded,
            "Spare Parts",
            1,
            viewProvider,
          ),
          _sidebarItem(
            Icons.precision_manufacturing_rounded,
            "Machines",
            4,
            viewProvider,
          ),
          _sidebarItem(Icons.business_rounded, "Departments", 5, viewProvider),
          _sidebarItem(Icons.storage_rounded, "Suppliers", 6, viewProvider),
          _sidebarItem(Icons.settings_rounded, "Settings", 8, viewProvider),
          const Spacer(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _sidebarToggle() {
    return Align(
      alignment: _isExpanded ? Alignment.centerRight : Alignment.center,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => setState(() => _isExpanded = !_isExpanded),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.all(8), // Smaller padding
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: _isExpanded
                  ? AppTheme.primary.withOpacity(0.12)
                  : Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _isExpanded
                  ? Icons.arrow_back_ios_new_rounded
                  : Icons.menu_rounded,
              color: Colors.white70,
              size: 18, // Slightly smaller icon
            ),
          ),
        ),
      ),
    );
  }

  Widget _sidebarItem(
    IconData icon,
    String label,
    int index,
    ViewProvider viewProvider,
  ) {
    bool isSelected = viewProvider.selectedIndex == index;
    final themeProvider = context.read<ThemeProvider>();

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => viewProvider.setIndex(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            // Use active primary color for background when selected
            color: isSelected
                ? AppTheme.getPrimary(themeProvider.mode)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: _isExpanded
                ? MainAxisAlignment.start
                : MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                // White icon when selected (on primary bg), grey otherwise
                color: isSelected ? Colors.white : AppTheme.textBody,
                size: 24,
              ),
              if (_isExpanded) ...[
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      // White text when selected
                      color: isSelected ? Colors.white : AppTheme.textBody,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.normal,
                      fontSize: 15, // Increased font size
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainContent(int selectedIndex) {
    switch (selectedIndex) {
      case 0:
        return const DashboardScreen();
      case 1:
        return const SparePartScreen();
      case 2:
        return const InvoiceScreen();
      case 3:
        return const RackScreen();
      case 4:
        return const MachineScreen();
      case 5:
        return const DepartmentScreen();
      case 6:
        return const SupplierScreen();
      case 7:
        return const IssuanceScreen();
      case 8:
        return const SettingsScreen();
      default:
        return const Center(child: Text("Coming Soon"));
    }
  }
}
