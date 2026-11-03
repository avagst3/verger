import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:verger/data/db/app_database.dart';
import 'package:verger/data/exceptions.dart';
import 'package:verger/data/models/inputs.dart';
import 'package:verger/data/repositories/auth_repository.dart';

sealed class AuthState {
  const AuthState();
}

/// Session is being restored at startup.
class AuthUnknown extends AuthState {
  const AuthUnknown();
}

class Unauthenticated extends AuthState {
  const Unauthenticated();
}

class Authenticating extends AuthState {
  const Authenticating();
}

/// A login/register attempt failed. The user is still logged out.
class AuthFailure extends Unauthenticated {
  final String message;

  const AuthFailure(this.message);
}

class Authenticated extends AuthState {
  final User user;

  const Authenticated(this.user);
}

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _repository;

  late final StreamSubscription<User> _linked;

  AuthCubit(this._repository) : super(const AuthUnknown()) {
    // A server link may move the user to its server id: follow it.
    _linked = _repository.serverLinked.listen((user) {
      if (state is Authenticated) emit(Authenticated(user));
    });
  }

  Future<void> restoreSession() async {
    final user = await _repository.restoreSession();
    emit(user == null ? const Unauthenticated() : Authenticated(user));
  }

  Future<void> login(String identifier, String password) =>
      _attempt(() => _repository.login(identifier, password));

  Future<void> register(RegisterInput input) =>
      _attempt(() => _repository.register(input));

  Future<void> signInWithGoogle() => _attempt(_repository.signInWithGoogle);

  /// Réglages: adds Google to the current account; `false` when the Google
  /// picker was closed. Throws an [AppException] to display.
  Future<bool> linkGoogle() async {
    final current = state;
    if (current is! Authenticated) return false;
    try {
      final user = await _repository.linkGoogle(current.user.id);
      if (!isClosed) emit(Authenticated(user));
      return true;
    } on GoogleSignInCanceledException {
      return false;
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    emit(const Unauthenticated());
  }

  @override
  Future<void> close() async {
    await _linked.cancel();
    return super.close();
  }

  Future<void> _attempt(Future<User> Function() action) async {
    emit(const Authenticating());
    try {
      emit(Authenticated(await action()));
    } on GoogleSignInCanceledException {
      // Picker closed: back to the login form, nothing to report.
      emit(const Unauthenticated());
    } on AppException catch (e) {
      emit(AuthFailure(e.message));
    }
  }
}
