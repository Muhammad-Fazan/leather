import '../../../../core/bloc/bloc.dart';

class HomeScrollState extends Equatable {
  const HomeScrollState({this.progress = 0});

  /// 0 → 1 across the sticky scroll track.
  final double progress;

  double get videoSeconds => progress * HomeScrollCubit.scrubSeconds;

  @override
  List<Object?> get props => [progress];
}

class HomeScrollCubit extends Cubit<HomeScrollState> {
  HomeScrollCubit() : super(const HomeScrollState());

  /// Sticky stage 100vh; scrub 0→12s over this many viewports of travel.
  static const scrubViewportMultiples = 4.0;
  static const scrubSeconds = 12.0;

  /// Transparent runway height (scrub travel + one pinned viewport).
  static double trackHeightFor(double viewportHeight) =>
      viewportHeight * (scrubViewportMultiples + 1.0);

  void onScroll({
    required double offset,
    required double viewportHeight,
  }) {
    final scrubRange =
        (viewportHeight * scrubViewportMultiples).clamp(1.0, double.infinity);
    final progress = (offset / scrubRange).clamp(0.0, 1.0);

    if ((progress - state.progress).abs() < 0.00005) return;
    emit(HomeScrollState(progress: progress));
  }
}
