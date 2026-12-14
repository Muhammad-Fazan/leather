import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Top-down rounded menu covering ~70% of the screen height.
Future<void> showGlassMenuSheet(
  BuildContext context, {
  required VoidCallback onShop,
  required VoidCallback onCart,
  required VoidCallback onHome,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close menu',
    barrierColor: Colors.black.withValues(alpha: 0.55),
    transitionDuration: const Duration(milliseconds: 360),
    pageBuilder: (context, animation, secondaryAnimation) {
      return const SizedBox.shrink();
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      final height = MediaQuery.sizeOf(context).height * 0.70;

      return Align(
        alignment: Alignment.topCenter,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, -1),
            end: Offset.zero,
          ).animate(curved),
          child: FadeTransition(
            opacity: curved,
            child: Material(
              color: Colors.transparent,
              child: SizedBox(
                height: height,
                width: double.infinity,
                child: _MenuPanel(
                  onClose: () => Navigator.of(context).pop(),
                  onHome: () {
                    Navigator.of(context).pop();
                    onHome();
                  },
                  onShop: () {
                    Navigator.of(context).pop();
                    onShop();
                  },
                  onCart: () {
                    Navigator.of(context).pop();
                    onCart();
                  },
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _MenuPanel extends StatelessWidget {
  const _MenuPanel({
    required this.onClose,
    required this.onHome,
    required this.onShop,
    required this.onCart,
  });

  final VoidCallback onClose;
  final VoidCallback onHome;
  final VoidCallback onShop;
  final VoidCallback onCart;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;

    return Padding(
      padding: EdgeInsets.fromLTRB(14, top + 8, 14, 0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.surfaceElevated.withValues(alpha: 0.92),
                  AppColors.background.withValues(alpha: 0.94),
                ],
              ),
              border: Border.all(
                color: AppColors.glassBorder.withValues(alpha: 0.35),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 8, 8),
                    child: Row(
                      children: [
                        Text(
                          'LEATHER',
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 4,
                                    color: AppColors.cream,
                                  ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: onClose,
                          icon: const Icon(
                            Icons.close_rounded,
                            color: AppColors.cream,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                    child: Text(
                      'Original leather goods',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.muted,
                          ),
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.glassBorder),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(12, 18, 12, 24),
                      children: [
                        _MenuItem(
                          label: 'Home',
                          icon: Icons.home_outlined,
                          onTap: onHome,
                        ),
                        _MenuItem(
                          label: 'Shop',
                          icon: Icons.storefront_outlined,
                          onTap: onShop,
                        ),
                        _MenuItem(
                          label: 'Wallets',
                          icon: Icons.account_balance_wallet_outlined,
                          onTap: onShop,
                        ),
                        _MenuItem(
                          label: 'Bags',
                          icon: Icons.work_outline,
                          onTap: onShop,
                        ),
                        _MenuItem(
                          label: 'Jackets',
                          icon: Icons.checkroom_outlined,
                          onTap: onShop,
                        ),
                        _MenuItem(
                          label: 'Cart',
                          icon: Icons.shopping_bag_outlined,
                          onTap: onCart,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: AppColors.glass.withValues(alpha: 0.08),
              border: Border.all(
                color: AppColors.glassBorder.withValues(alpha: 0.18),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: AppColors.amber, size: 22),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.cream,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.4,
                        ),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.muted.withValues(alpha: 0.8),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
