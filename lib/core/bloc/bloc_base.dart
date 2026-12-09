import 'dart:async';

import 'cubit.dart';

/// Minimal event-driven BLoC with sequential event processing.
abstract class Bloc<Event, State> extends Cubit<State> {
  Bloc(super.initialState) {
    _subscription = _eventController.stream.asyncMap(_dispatch).listen((_) {});
  }

  final _eventController = StreamController<Event>.broadcast();
  final Map<Type, FutureOr<void> Function(dynamic event, Emitter<State> emit)> _handlers = {};
  late final StreamSubscription<void> _subscription;

  void add(Event event) {
    if (_eventController.isClosed) return;
    _eventController.add(event);
  }

  void on<E extends Event>(
    FutureOr<void> Function(E event, Emitter<State> emit) handler,
  ) {
    _handlers[E] = (event, emit) => handler(event as E, emit);
  }

  Future<void> _dispatch(Event event) async {
    final handler = _handlers[event.runtimeType];
    if (handler == null) return;
    await handler(event, Emitter(_safeEmit));
  }

  void _safeEmit(State state) => emit(state);

  @override
  Future<void> close() async {
    await _subscription.cancel();
    await _eventController.close();
    await super.close();
  }
}

class Emitter<State> {
  Emitter(this._emit);

  final void Function(State state) _emit;

  void call(State state) => _emit(state);
}
