import 'dart:async';

import 'package:flutter/foundation.dart';

/// Minimal Cubit — same mental model as `package:flutter_bloc`.
abstract class Cubit<State> {
  Cubit(this._state);

  State _state;
  final _controller = StreamController<State>.broadcast();
  var _closed = false;

  State get state => _state;

  Stream<State> get stream => _controller.stream;

  @protected
  void emit(State state) {
    if (_closed || state == _state) return;
    _state = state;
    _controller.add(state);
  }

  @mustCallSuper
  Future<void> close() async {
    _closed = true;
    await _controller.close();
  }
}
