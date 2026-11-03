import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:verger/data/db/app_database.dart';
import 'package:verger/state/auth/auth_cubit.dart';

extension CurrentUser on BuildContext {
  /// The logged-in user. Only valid on routes guarded by the router redirect.
  User get currentUser => switch (read<AuthCubit>().state) {
    Authenticated(:final user) => user,
    _ => throw StateError('No authenticated user'),
  };
}
