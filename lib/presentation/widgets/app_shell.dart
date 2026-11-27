import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../dashboard/dashboard_screen.dart';
import '../sales_ledger/sales_ledger_screen.dart';
import '../customers/customers_screen.dart';
import '../receive/receive_screen.dart';
import '../products/products_screen.dart';
import '../settings/settings_screen.dart';
import '../shop/shop_screen.dart';
import '../../core/theme/app_theme.dart';
import '../../core/providers/sync_provider.dart';
import '../../data/datasources/sync_service.dart';

import 'package:flutter/foundation.dart';
import '../../core/services/pwa_installer.dart';
import 'pwa_install_modal.dart';

class TabNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void setTab(int i) => state = i;
}

final currentTabProvider = NotifierProvider<TabNotifier, int>(TabNotifier.new);

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  static const _screens = [
    DashboardScreen(),
    ReceiveScreen(),
    SalesLedgerScreen(),
    CustomersScreen(),
    ShopScreen(),
    ProductsScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    if (kIsWeb && !PwaService.isInstalled && !PwaService.hasPromptedThisSession) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future.delayed(const Duration(milliseconds: 900), () {
          if (mounted) PwaInstallModal.show(context);
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentTab = ref.watch(currentTabProvider);

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.05),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          );
        },
        child: IndexedStack(
          key: ValueKey(currentTab),
          index: currentTab,
          children: _screens,
        ),
      ),
      bottomNavigationBar: _ModernBottomNav(
        currentIndex: currentTab,
        onTap: (i) => ref.read(currentTabProvider.notifier).setTab(i),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
}

class _ModernBottomNav extends ConsumerWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _ModernBottomNav({
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncStatus = ref.watch(syncStatusProvider);
    final hasPending = syncStatus.value == SyncStatus.pending ||
        syncStatus.value == SyncStatus.syncing;

    final items = [
      _NavItemData(icon: Icons.home_rounded, activeIcon: Icons.home_rounded, label: 'Home'),
      _NavItemData(icon: Icons.download_rounded, activeIcon: Icons.download_rounded, label: 'Stock Received'),
      _NavItemData(icon: Icons.receipt_long_rounded, activeIcon: Icons.receipt_long_rounded, label: 'Sales'),
      _NavItemData(icon: Icons.people_rounded, activeIcon: Icons.people_rounded, label: 'Customers Dept'),
      _NavItemData(icon: Icons.shopping_bag_rounded, activeIcon: Icons.shopping_bag_rounded, label: 'Supplier Dept'),
      _NavItemData(icon: Icons.storefront_rounded, activeIcon: Icons.storefront_rounded, label: 'Store'),
      _NavItemData(icon: Icons.settings_rounded, activeIcon: Icons.settings_rounded, label: 'Settings'),
    ];

    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      color: Theme.of(context).colorScheme.surface,
      padding: EdgeInsets.fromLTRB(8, 6, 8, bottomPadding + 10),
      child: Container(
        height: 72,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: const Color(0xFFE2E8F0),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(items.length, (i) {
            final item = items[i];
            final isSelected = i == currentIndex;
            return Expanded(
              child: GestureDetector(
                onTap: () => onTap(i),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          // Active indicator background
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            width: isSelected ? 40 : 0,
                            height: isSelected ? 28 : 0,
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          // Icon with sync badge
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 200),
                                child: Icon(
                                  isSelected ? item.activeIcon : item.icon,
                                  key: ValueKey(isSelected),
                                  size: 22,
                                  color: isSelected
                                      ? AppTheme.primaryColor
                                      : const Color(0xFF94A3B8),
                                ),
                              ),
                              // Sync status dot on home tab
                              if (i == 0 && hasPending)
                                Positioned(
                                  right: -2,
                                  top: -2,
                                  child: Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: AppTheme.warningColor,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppTheme.surfaceColor,
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 250),
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected
                              ? AppTheme.primaryColor
                              : const Color(0xFF94A3B8),
                          letterSpacing: -0.3,
                          height: 1.1,
                        ),
                        child: Text(
                          item.label,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _NavItemData {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const _NavItemData({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}
