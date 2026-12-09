import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/bloc/bloc.dart';
import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/cart/presentation/bloc/cart_bloc.dart';
import 'features/catalog/domain/usecases/get_product_by_id.dart';
import 'features/catalog/presentation/bloc/catalog_bloc.dart';
import 'features/home/presentation/cubit/home_scroll_cubit.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const LeatherApp());
}

class LeatherApp extends StatelessWidget {
  const LeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<GetProductById>(
      value: Injection.getProductById,
      child: BlocProvider(
        create: (_) => CartBloc(),
        child: BlocProvider(
          create: (_) => CatalogBloc(Injection.getProducts),
          child: BlocProvider(
            create: (_) => HomeScrollCubit(),
            child: MaterialApp(
              title: 'LEATHER',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.dark,
              initialRoute: AppRoutes.home,
              onGenerateRoute: AppRoutes.onGenerateRoute,
            ),
          ),
        ),
      ),
    );
  }
}
