import 'package:flutter/material.dart';

import '../../features/cart/presentation/pages/cart_page.dart';
import '../../features/catalog/presentation/pages/product_detail_page.dart';
import '../../features/catalog/presentation/pages/shop_page.dart';
import '../../features/home/presentation/pages/home_page.dart';

abstract final class AppRoutes {
  static const home = '/';
  static const shop = '/shop';
  static const cart = '/cart';
  static const product = '/product';

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final name = settings.name ?? home;
    if (name == home) {
      return MaterialPageRoute(builder: (_) => const HomePage(), settings: settings);
    }
    if (name == shop) {
      return MaterialPageRoute(builder: (_) => const ShopPage(), settings: settings);
    }
    if (name == cart) {
      return MaterialPageRoute(builder: (_) => const CartPage(), settings: settings);
    }
    if (name.startsWith('$product/')) {
      final id = name.substring(product.length + 1);
      return MaterialPageRoute(
        builder: (_) => ProductDetailPage(productId: id),
        settings: settings,
      );
    }
    return MaterialPageRoute(
      builder: (_) => const Scaffold(body: Center(child: Text('Not found'))),
      settings: settings,
    );
  }
}

extension AppNavigator on BuildContext {
  void goHome() => Navigator.of(this).pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);

  void openShop() => Navigator.of(this).pushNamed(AppRoutes.shop);

  void openCart() => Navigator.of(this).pushNamed(AppRoutes.cart);

  void openProduct(String id) => Navigator.of(this).pushNamed('${AppRoutes.product}/$id');
}
