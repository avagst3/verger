import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

sealed class WatchState<T> {
  const WatchState();
}

class WatchLoading<T> extends WatchState<T> {
  const WatchLoading();
}

class WatchData<T> extends WatchState<T> {
  final T data;

  const WatchData(this.data);
}

/// The watched row does not exist (anymore), e.g. after a deletion.
class WatchNotFound<T> extends WatchState<T> {
  const WatchNotFound();
}

class WatchError<T> extends WatchState<T> {
  const WatchError();
}

/// Mirrors a repository stream of a single item (detail pages).
class WatchCubit<T extends Object> extends Cubit<WatchState<T>> {
  late final StreamSubscription<T?> _subscription;

  WatchCubit(Stream<T?> source) : super(WatchLoading<T>()) {
    _subscription = source.listen(
      (value) => emit(value == null ? WatchNotFound<T>() : WatchData<T>(value)),
      onError: (Object _) => emit(WatchError<T>()),
    );
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
