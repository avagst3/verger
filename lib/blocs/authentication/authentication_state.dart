part of 'authentication_bloc.dart';

sealed class AuthenticationState extends Equatable {
  const AuthenticationState();

  @override
  List<Object> get props => [];
}

final class AuthenticationLoadingState extends AuthenticationState {}

final class AuthenticationUnauthenticatedState extends AuthenticationState {}

final class AuthenticationSuccessState extends AuthenticationState {
  const AuthenticationSuccessState(this.user);

  final User user;

  @override
  List<Object> get props => [user];
}

final class AuthenticationFailureState extends AuthenticationState {
  const AuthenticationFailureState(this.error);

  final String error;

  @override
  List<Object> get props => [error];
}
