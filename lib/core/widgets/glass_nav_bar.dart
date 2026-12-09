import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'glass_menu_sheet.dart';

class GlassNavBar extends StatelessWidget {
  const GlassNavBar({
    super.key,
    required this.onShop,
    required this.onCart,
    required this.onHome,
    this.cartCount = 0,
  });

  final VoidCallback onShop;
  final VoidCallback onCart;
  final VoidCallback onHome;
  final int cartCount;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    // Only ~1/2 inch below the top (not 20% of the screen).
    final topInset = MediaQuery.paddingOf(context).top + 40;

    return Padding(
      padding: EdgeInsets.only(top: topInset),
      child: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: size.width * 0.80,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.glass.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: AppColors.glassBorder.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Menu',
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 36,
                        minHeight: 36,
                      ),
                      onPressed: () => showGlassMenuSheet(
                        context,
                        onHome: onHome,
                        onShop: onShop,
                        onCart: onCart,
                      ),
                      icon: const Icon(
                        Icons.menu_rounded,
                        color: AppColors.cream,
                        size: 22,
                      ),
                    ),
                    Text(
                      'LEATHER',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: 3.2,
                            color: AppColors.cream,
                            fontSize: 14,
                          ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Original. Handcrafted.',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppColors.muted,
                              letterSpacing: 0.3,
                              fontSize: 10,
                            ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    _NavLink(label: 'SHOP', onTap: onShop),
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 36,
                            minHeight: 36,
                          ),
                          onPressed: onCart,
                          icon: const Icon(
                            Icons.shopping_bag_outlined,
                            color: AppColors.cream,
                            size: 20,
                          ),
                        ),
                        if (cartCount > 0)
                          Positioned(
                            right: 2,
                            top: 2,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.cognac,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '$cartCount',
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.cream,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        minimumSize: const Size(0, 32),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        label,
        style: const TextStyle(
          letterSpacing: 1.4,
          fontWeight: FontWeight.w600,
          fontSize: 11,
        ),
      ),
    );
  }
}
