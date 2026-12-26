import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/dealer_account.dart';
import '../providers/auth_provider.dart';
import '../screens/home_screen.dart';
import '../screens/motor_list_screen.dart';
import '../screens/transactions_screen.dart';
import '../screens/more_screen.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/app_logo.dart';
import '../widgets/responsive.dart';
import 'app_routes.dart';

class _TabItem {
  final String label;
  final IconData icon;
  final IconData selectedIcon;

  const _TabItem(this.label, this.icon, this.selectedIcon);
}

const List<_TabItem> _tabs = [
  _TabItem('Dasbor', Icons.space_dashboard_outlined, Icons.space_dashboard_rounded),
  _TabItem('Stok', Icons.two_wheeler_outlined, Icons.two_wheeler),
  _TabItem('Transaksi', Icons.receipt_long_outlined, Icons.receipt_long_rounded),
  _TabItem('Lainnya', Icons.widgets_outlined, Icons.widgets_rounded),
];

/// Cangkang aplikasi setelah login.
///
/// - Layar sempit (< 600dp): [NavigationBar] bawah dengan empat tujuan.
/// - Layar ≥ 600dp: sidebar kiri (rail ringkas pada ukuran medium, sidebar
///   penuh pada ukuran expanded/large).
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  void _goTo(int index) {
    if (index == _index) return;
    setState(() => _index = index);
  }

  List<Widget> _buildPages() => [
        HomeScreen(onNavigate: _goTo),
        const MotorListScreen(),
        const TransactionsScreen(),
        const MoreScreen(),
      ];

  @override
  Widget build(BuildContext context) {
    final wide = context.isTablet;
    final pages = _buildPages();

    if (!wide) {
      return Scaffold(
        body: SafeArea(
          bottom: false,
          child: IndexedStack(index: _index, children: pages),
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.surfaceLow,
            border: Border(top: BorderSide(color: AppColors.outline)),
          ),
          child: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: _goTo,
            destinations: [
              for (final tab in _tabs)
                NavigationDestination(
                  icon: Icon(tab.icon),
                  selectedIcon: Icon(tab.selectedIcon),
                  label: tab.label,
                ),
            ],
          ),
        ),
      );
    }

    final extended = context.isExpanded;
    return Scaffold(
      body: Row(
        children: [
          _AppSidebar(
            index: _index,
            extended: extended,
            onSelect: _goTo,
          ),
          Expanded(
            child: SafeArea(
              child: IndexedStack(index: _index, children: pages),
            ),
          ),
        ],
      ),
    );
  }
}

class _AppSidebar extends StatelessWidget {
  final int index;
  final bool extended;
  final ValueChanged<int> onSelect;

  const _AppSidebar({
    required this.index,
    required this.extended,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final account = context.watch<AuthProvider>().account;
    final width = extended ? 248.0 : 88.0;

    return Container(
      width: width,
      decoration: const BoxDecoration(
        color: AppColors.surfaceLow,
        border: Border(right: BorderSide(color: AppColors.outline)),
      ),
      child: SafeArea(
        right: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment:
                        extended ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          extended ? AppSpacing.xl : 0,
                          AppSpacing.xl,
                          extended ? AppSpacing.xl : 0,
                          AppSpacing.lg,
                        ),
                        child: extended
                            ? const BikelyLogo(size: 24)
                            : const Center(child: BikelyLogo(size: 22, showWordmark: false)),
                      ),
                      if (extended)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.xl,
                            0,
                            AppSpacing.xl,
                            AppSpacing.sm,
                          ),
                          child: Text(
                            'RUANG KERJA',
                            style: AppTypography.overline.copyWith(color: AppColors.textMuted),
                          ),
                        ),
                      for (var i = 0; i < _tabs.length; i++) ...[
                        if (i > 0) const SizedBox(height: 6),
                        _SidebarItem(
                          tab: _tabs[i],
                          selected: i == index,
                          extended: extended,
                          onTap: () => onSelect(i),
                        ),
                      ],
                      const Spacer(),
                      const SizedBox(height: AppSpacing.lg),
                      if (extended)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                          child: _AccountCard(account: account),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: _AvatarButton(account: account),
                        ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          extended ? AppSpacing.xl : 0,
                          AppSpacing.md,
                          extended ? AppSpacing.xl : 0,
                          AppSpacing.lg,
                        ),
                        child: Center(
                          child: Text(
                            extended ? 'BIKELY v1.0 · Data lokal' : 'v1.0',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppColors.textMuted,
                                  fontSize: 11,
                                ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final _TabItem tab;
  final bool selected;
  final bool extended;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.tab,
    required this.selected,
    required this.extended,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? AppColors.primary : AppColors.textSecondary;
    final decoration = BoxDecoration(
      color: selected ? AppColors.primaryContainer : Colors.transparent,
      borderRadius: AppRadius.smAll,
      border: Border.all(
        color: selected ? AppColors.primary.withValues(alpha: 0.35) : Colors.transparent,
      ),
    );

    if (!extended) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: AppRadius.smAll,
            onTap: onTap,
            child: Container(
              width: 60,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: decoration,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(selected ? tab.selectedIcon : tab.icon, size: 22, color: foreground),
                  const SizedBox(height: 4),
                  Text(
                    tab.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppTypography.body,
                      fontSize: 10.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: foreground,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: AppRadius.smAll,
          onTap: onTap,
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: decoration,
            child: Row(
              children: [
                Icon(selected ? tab.selectedIcon : tab.icon, size: 21, color: foreground),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    tab.label,
                    style: TextStyle(
                      fontFamily: AppTypography.body,
                      fontSize: 14,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? AppColors.textPrimary : AppColors.textSecondary,
                    ),
                  ),
                ),
                if (selected)
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  final DealerAccount? account;
  const _AccountCard({required this.account});

  @override
  Widget build(BuildContext context) {
    final akun = account;
    return Material(
      color: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.smAll,
        side: BorderSide(color: AppColors.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: akun == null ? null : () => AppRoutes.profile(context),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              _InitialsAvatar(account: akun, size: 36),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      akun?.namaLengkap ?? 'Admin',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(fontSize: 13.5),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      akun?.namaDealer ?? 'Dealer',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textMuted,
                            fontSize: 11.5,
                          ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, size: 18, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _AvatarButton extends StatelessWidget {
  final DealerAccount? account;
  const _AvatarButton({required this.account});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Profil admin',
      child: InkWell(
        borderRadius: AppRadius.pillAll,
        onTap: () => AppRoutes.profile(context),
        child: _InitialsAvatar(account: account, size: 40),
      ),
    );
  }
}

class _InitialsAvatar extends StatelessWidget {
  final DealerAccount? account;
  final double size;

  const _InitialsAvatar({required this.account, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.45)),
      ),
      child: Text(
        account?.inisial ?? 'D',
        style: TextStyle(
          fontFamily: AppTypography.body,
          fontSize: size * 0.36,
          fontWeight: FontWeight.w700,
          color: AppColors.onPrimaryContainer,
        ),
      ),
    );
  }
}
