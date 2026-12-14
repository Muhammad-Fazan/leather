import 'package:flutter/widgets.dart';

import 'cubit.dart';

class BlocProvider<T extends Cubit<dynamic>> extends StatefulWidget {
  const BlocProvider({
    super.key,
    required this.create,
    required this.child,
  });

  final T Function(BuildContext context) create;
  final Widget child;

  static T of<T extends Cubit<dynamic>>(BuildContext context, {bool listen = false}) {
    final inherited = listen
        ? context.dependOnInheritedWidgetOfExactType<_BlocInherited<T>>()
        : context.getInheritedWidgetOfExactType<_BlocInherited<T>>();
    assert(inherited != null, 'BlocProvider<$T> not found in context');
    return inherited!.bloc;
  }

  @override
  State<BlocProvider<T>> createState() => _BlocProviderState<T>();
}

class _BlocProviderState<T extends Cubit<dynamic>> extends State<BlocProvider<T>> {
  late final T _bloc = widget.create(context);

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _BlocInherited<T>(bloc: _bloc, child: widget.child);
  }
}

class MultiBlocProvider extends StatelessWidget {
  const MultiBlocProvider({
    super.key,
    required this.providers,
    required this.child,
  });

  final List<BlocProvider> providers;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return providers.reversed.fold<Widget>(
      child,
      (child, provider) => BlocProvider(
        create: provider.create,
        child: child,
      ),
    );
  }
}

class RepositoryProvider<T> extends InheritedWidget {
  const RepositoryProvider({
    super.key,
    required this.value,
    required super.child,
  });

  final T value;

  static T of<T>(BuildContext context) {
    final inherited = context.getInheritedWidgetOfExactType<RepositoryProvider<T>>();
    assert(inherited != null, 'RepositoryProvider<$T> not found');
    return inherited!.value;
  }

  @override
  bool updateShouldNotify(RepositoryProvider<T> oldWidget) => value != oldWidget.value;
}

class MultiRepositoryProvider extends StatelessWidget {
  const MultiRepositoryProvider({
    super.key,
    required this.providers,
    required this.child,
  });

  final List<RepositoryProvider<dynamic>> providers;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return providers.reversed.fold<Widget>(
      child,
      (child, provider) => RepositoryProvider(
        value: provider.value,
        child: child,
      ),
    );
  }
}

class _BlocInherited<T extends Cubit<dynamic>> extends InheritedWidget {
  const _BlocInherited({required this.bloc, required super.child});

  final T bloc;

  @override
  bool updateShouldNotify(_BlocInherited<T> oldWidget) => bloc != oldWidget.bloc;
}

extension BlocRead on BuildContext {
  T read<T extends Cubit<dynamic>>() => BlocProvider.of<T>(this);

  T watch<T extends Cubit<dynamic>>() => BlocProvider.of<T>(this, listen: true);
}
