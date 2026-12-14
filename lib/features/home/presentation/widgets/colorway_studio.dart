import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';

class Colorway {
  const Colorway({
    required this.name,
    required this.asset,
    required this.field,
    required this.ink,
  });

  final String name;
  final String asset;
  final Color field;
  final Color ink;
}

/// Wallet color variants — used on product detail, not the home page.
const walletColorways = <Colorway>[
  Colorway(
    name: 'Burgundy',
    asset: AppAssets.cardBurgundy,
    field: Color(0xFF7A2432),
    ink: Color(0xFFFFF6F4),
  ),
  Colorway(
    name: 'Orange',
    asset: AppAssets.cardOrange,
    field: Color(0xFFE24A28),
    ink: Color(0xFFFFF6F2),
  ),
  Colorway(
    name: 'Forest',
    asset: AppAssets.cardForest,
    field: Color(0xFF1B6B45),
    ink: Color(0xFFF3FFF8),
  ),
  Colorway(
    name: 'Sky',
    asset: AppAssets.cardSky,
    field: Color(0xFF8FBFDA),
    ink: Color(0xFF163040),
  ),
];

/// Bag color variants — ready for bag product pages.
const bagColorways = <Colorway>[
  Colorway(
    name: 'Cognac',
    asset: AppAssets.bagCarry,
    field: Color(0xFF6B3A1E),
    ink: Color(0xFFFFF4EC),
  ),
  Colorway(
    name: 'Espresso',
    asset: AppAssets.wallet08,
    field: Color(0xFF2A1A12),
    ink: Color(0xFFF5EDE4),
  ),
];

List<Colorway> colorwaysForCategory(String categoryName) {
  switch (categoryName) {
    case 'wallets':
      return walletColorways;
    case 'bags':
      return bagColorways;
    default:
      return const [];
  }
}

/// Swipeable color picker for a product detail page.
class ProductColorPicker extends StatefulWidget {
  const ProductColorPicker({
    super.key,
    required this.colorways,
    required this.onChanged,
    this.initialIndex = 0,
  });

  final List<Colorway> colorways;
  final ValueChanged<Colorway> onChanged;
  final int initialIndex;

  @override
  State<ProductColorPicker> createState() => _ProductColorPickerState();
}

class _ProductColorPickerState extends State<ProductColorPicker> {
  late final PageController _pages;
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, widget.colorways.length - 1);
    _pages = PageController(initialPage: _index);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.colorways.isEmpty) return;
      widget.onChanged(widget.colorways[_index]);
    });
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int index) {
    final next = index.clamp(0, widget.colorways.length - 1);
    _pages.animateToPage(
      next,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.colorways.isEmpty) return const SizedBox.shrink();
    final current = widget.colorways[_index];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'COLOUR',
          style: TextStyle(
            letterSpacing: 2.2,
            color: Color(0xFF9A8A7A),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          current.name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 220,
          child: PageView.builder(
            controller: _pages,
            itemCount: widget.colorways.length,
            onPageChanged: (value) {
              setState(() => _index = value);
              widget.onChanged(widget.colorways[value]);
            },
            itemBuilder: (context, index) {
              final colorway = widget.colorways[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colorway.field,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Image.asset(colorway.asset, fit: BoxFit.contain),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (var i = 0; i < widget.colorways.length; i++)
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: GestureDetector(
                  onTap: () => _go(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: i == _index ? 28 : 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: widget.colorways[i].field,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                        color: i == _index ? Colors.white : Colors.white24,
                        width: i == _index ? 2 : 1,
                      ),
                    ),
                  ),
                ),
              ),
            const Spacer(),
            Text(
              '${_index + 1} / ${widget.colorways.length}',
              style: const TextStyle(color: Color(0xFF9A8A7A), fontSize: 13),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'Swipe to compare colours',
          style: TextStyle(color: Color(0xFF7A7066), fontSize: 13),
        ),
      ],
    );
  }
}
