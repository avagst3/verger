import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

enum ListStatus { loading, loaded, error }

class ListState<T> {
  final ListStatus status;
  final List<T> all;

  /// [all] filtered by [query].
  final List<T> items;
  final String query;
  final String? error;

  const ListState({
    this.status = ListStatus.loading,
    this.all = const [],
    this.items = const [],
    this.query = '',
    this.error,
  });
}

/// Mirrors a repository stream and filters it locally with a search query.
abstract class SearchableListCubit<T> extends Cubit<ListState<T>> {
  late final StreamSubscription<List<T>> _subscription;

  SearchableListCubit(Stream<List<T>> source) : super(ListState<T>()) {
    _subscription = source.listen(
      (all) => emit(_build(ListStatus.loaded, all, state.query)),
      onError: (Object e) => emit(
        ListState<T>(
          status: ListStatus.error,
          all: state.all,
          items: state.items,
          query: state.query,
          error: 'Impossible de charger les données',
        ),
      ),
    );
  }

  /// Whether [item] matches the lower-cased, trimmed [query] (may be empty)
  /// and any extra filter of the subclass.
  bool matches(T item, String query);

  void search(String query) => emit(_build(state.status, state.all, query));

  /// Re-applies [matches] (call after changing filters held by a subclass).
  void refilter() => emit(_build(state.status, state.all, state.query));

  ListState<T> _build(ListStatus status, List<T> all, String query) {
    final q = query.trim().toLowerCase();
    return ListState<T>(
      status: status,
      all: all,
      items: all.where((e) => matches(e, q)).toList(),
      query: query,
    );
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
