import 'package:flutter/widgets.dart';

import 'bloc_provider.dart';
import 'cubit.dart';

class BlocBuilder<B extends Cubit<S>, S> extends StatelessWidget {
  const BlocBuilder({
    super.key,
    required this.builder,
    this.bloc,
    this.buildWhen,
  });

  final B? bloc;
  final Widget Function(BuildContext context, S state) builder;
  final bool Function(S previous, S current)? buildWhen;

  @override
  Widget build(BuildContext context) {
    final cubit = bloc ?? context.read<B>();
    return StreamBuilder<S>(
      stream: cubit.stream,
      initialData: cubit.state,
      builder: (context, snapshot) {
        return builder(context, snapshot.data as S);
      },
    );
  }
}
