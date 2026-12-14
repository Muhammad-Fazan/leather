import 'package:flutter/material.dart';

import '../../../../core/bloc/bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glass_nav_bar.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../home/presentation/widgets/colorway_studio.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/get_product_by_id.dart';

class ProductDetailPage extends StatefulWidget {
  const ProductDetailPage({super.key, required this.productId});

  final String productId;

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  Product? _product;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final repo = RepositoryProvider.of<GetProductById>(context);
    final product = await repo(widget.productId);
    if (!mounted) return;
    setState(() {
      _product = product;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.cognac)),
      );
    }
    final product = _product;
    if (product == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Product not found')),
      );
    }

    final variants = colorwaysForCategory(product.category.name);
    if (variants.isNotEmpty) {
      return _ColorwayDetailScreen(product: product, colorways: variants);
    }

    return _SimpleDetailScreen(product: product);
  }
}

/// Video-style full-screen colour pages: one colour fills the whole screen.
class _ColorwayDetailScreen extends StatefulWidget {
  const _ColorwayDetailScreen({
    required this.product,
    required this.colorways,
  });

  final Product product;
  final List<Colorway> colorways;

  @override
  State<_ColorwayDetailScreen> createState() => _ColorwayDetailScreenState();
}

class _ColorwayDetailScreenState extends State<_ColorwayDetailScreen> {
  late final PageController _pages;
  var _index = 0;

  @override
  void initState() {
    super.initState();
    _pages = PageController();
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Colorway get _current => widget.colorways[_index];

  void _go(int index) {
    final next = index.clamp(0, widget.colorways.length - 1);
    _pages.animateToPage(
      next,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  void _addToCart() {
    context.read<CartBloc>().add(CartItemAdded(widget.product));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${widget.product.name} · ${_current.name} added to bag',
        ),
        backgroundColor: AppColors.surfaceElevated,
        action: SnackBarAction(
          label: 'VIEW',
          textColor: AppColors.amber,
          onPressed: () => context.openCart(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ink = _current.ink;

    return Scaffold(
      backgroundColor: _current.field,
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 320),
        color: _current.field,
        child: Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(
              child: Center(
                child: Opacity(
                  opacity: 0.12,
                  child: Text(
                    'LEATHER',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: ink,
                      fontSize: MediaQuery.sizeOf(context).width * 0.22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 8,
                      height: 0.9,
                    ),
                  ),
                ),
              ),
            ),
            PageView.builder(
              controller: _pages,
              itemCount: widget.colorways.length,
              onPageChanged: (value) => setState(() => _index = value),
              itemBuilder: (context, index) {
                final colorway = widget.colorways[index];
                return _ColorSlide(colorway: colorway);
              },
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: BlocBuilder<CartBloc, CartState>(
                builder: (context, cart) {
                  return GlassNavBar(
                    cartCount: cart.totalCount,
                    onHome: () => context.goHome(),
                    onShop: () => context.openShop(),
                    onCart: () => context.openCart(),
                  );
                },
              ),
            ),
            Positioned(
              top: MediaQuery.paddingOf(context).top + 8,
              left: 8,
              child: IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: Icon(Icons.arrow_back_ios_new, color: ink, size: 18),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${_labelFor(widget.product)}  —  ${_pad(_index + 1)} / ${_pad(widget.colorways.length)}',
                        style: TextStyle(
                          color: ink.withValues(alpha: 0.85),
                          letterSpacing: 1.6,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _current.name.toUpperCase(),
                        style: TextStyle(
                          color: ink,
                          fontSize: 34,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'USD ${widget.product.price.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: ink,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            onPressed: _index == 0 ? null : () => _go(_index - 1),
                            icon: Icon(
                              Icons.chevron_left,
                              color: ink.withValues(alpha: _index == 0 ? 0.3 : 1),
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: _addToCart,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: ink,
                              side: BorderSide(color: ink, width: 1.2),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 28,
                                vertical: 14,
                              ),
                              shape: const RoundedRectangleBorder(),
                            ),
                            child: const Text(
                              'ADD TO CART',
                              style: TextStyle(
                                letterSpacing: 1.8,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: _index == widget.colorways.length - 1
                                ? null
                                : () => _go(_index + 1),
                            icon: Icon(
                              Icons.chevron_right,
                              color: ink.withValues(
                                alpha: _index == widget.colorways.length - 1
                                    ? 0.3
                                    : 1,
                              ),
                              size: 28,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < widget.colorways.length; i++)
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: i == _index ? 22 : 10,
                              height: 2,
                              color: ink.withValues(
                                alpha: i == _index ? 1 : 0.35,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _labelFor(Product product) {
    switch (product.category) {
      case ProductCategory.wallets:
        return 'CARD HOLDER';
      case ProductCategory.bags:
        return 'BAG';
      case ProductCategory.jackets:
        return 'JACKET';
    }
  }

  String _pad(int n) => n.toString().padLeft(2, '0');
}

class _ColorSlide extends StatelessWidget {
  const _ColorSlide({required this.colorway});

  final Colorway colorway;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final narrow = size.width < 700;
    final walletWidth = size.width * (narrow ? 0.88 : 0.62);

    return ColoredBox(
      color: colorway.field,
      child: Center(
        child: Padding(
          padding: EdgeInsets.only(
            bottom: narrow ? 200 : 170,
            top: narrow ? 120 : 130,
          ),
          child: Image.asset(
            colorway.asset,
            fit: BoxFit.contain,
            width: walletWidth,
          ),
        ),
      ),
    );
  }
}

/// Fallback for jackets (no colour variants yet).
class _SimpleDetailScreen extends StatelessWidget {
  const _SimpleDetailScreen({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(product.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 120),
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: Image.asset(product.imageAsset, fit: BoxFit.contain),
          ),
          const SizedBox(height: 20),
          Text(
            product.category.name.toUpperCase(),
            style: const TextStyle(
              letterSpacing: 2.5,
              color: AppColors.muted,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            product.name,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            product.priceLabel,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.amber,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 16),
          Text(
            product.description,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.muted,
                  height: 1.5,
                ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.cognac,
              foregroundColor: AppColors.cream,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            onPressed: () {
              context.read<CartBloc>().add(CartItemAdded(product));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${product.name} added to bag')),
              );
            },
            child: const Text('ADD TO CART'),
          ),
        ),
      ),
    );
  }
}
