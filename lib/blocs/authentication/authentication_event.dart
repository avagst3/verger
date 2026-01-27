part of 'authentication_bloc.dart';

sealed class AuthenticationEvent extends Equatable {
  const AuthenticationEvent();

  @override
  List<Object> get props => [];
}

final class AuthenticationSignInEvent extends AuthenticationEvent {
  final String login;
  final String password;

  const AuthenticationSignInEvent({
    required this.login,
    required this.password,
  });

  @override
  List<Object> get props => [login, password];
}

final class AuthenticationSignUpEvent extends AuthenticationEvent {
  final String email;
  final String login;
  final String password;

  const AuthenticationSignUpEvent({
    required this.email,
    required this.password,
    required this.login,
  });

  @override
  List<Object> get props => [email, login, password];
}

final class AuthenticationSignOutEvent extends AuthenticationEvent {
  const AuthenticationSignOutEvent();

  @override
  List<Object> get props => [];
}

final class AuthenticationCheckEvent extends AuthenticationEvent {
  const AuthenticationCheckEvent();

  @override
  List<Object> get props => [];
}

final class AuthenticationUnauthenticatedEvent extends AuthenticationEvent {
  const AuthenticationUnauthenticatedEvent();

  @override
  List<Object> get props => [];
}
