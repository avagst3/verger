import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:verger/data/models/entities/user.dart';
import 'package:verger/data/repositories/authentication_repository.dart';

part 'authentication_event.dart';
part 'authentication_state.dart';

class AuthenticationBloc
    extends Bloc<AuthenticationEvent, AuthenticationState> {
  final AuthenticationRepository authenticationRepository;

  AuthenticationBloc(this.authenticationRepository)
    : super(AuthenticationLoadingState()) {
    on<AuthenticationSignInEvent>(_onSignIn);
    on<AuthenticationSignUpEvent>(_onSignUp);
    on<AuthenticationSignOutEvent>(_onSignOut);
    on<AuthenticationCheckEvent>(_onCheck);
  }

  Future<void> _onSignIn(
    AuthenticationSignInEvent event,
    Emitter<AuthenticationState> emit,
  ) async {
    emit(AuthenticationLoadingState());
    try {
      final user = await authenticationRepository.signIn(
        login: event.login,
        password: event.password,
      );
      emit(AuthenticationSuccessState(user));
    } catch (e) {
      emit(AuthenticationFailureState(e.toString()));
    }
  }

  Future<void> _onSignUp(
    AuthenticationSignUpEvent event,
    Emitter<AuthenticationState> emit,
  ) async {
    emit(AuthenticationLoadingState());
    try {
      final user = await authenticationRepository.signUp(
        email: event.email,
        password: event.password,
        login: event.login,
      );
      emit(AuthenticationSuccessState(user));
    } catch (e) {
      emit(AuthenticationFailureState(e.toString()));
    }
  }

  Future<void> _onSignOut(
    AuthenticationSignOutEvent event,
    Emitter<AuthenticationState> emit,
  ) async {
    emit(AuthenticationLoadingState());
    try {
      await authenticationRepository.signOut();
      emit(AuthenticationUnauthenticatedState());
    } catch (e) {
      emit(AuthenticationFailureState(e.toString()));
    }
  }

  Future<void> _onCheck(
    AuthenticationCheckEvent event,
    Emitter<AuthenticationState> emit,
  ) async {
    emit(AuthenticationLoadingState());
    try {
      final user = await authenticationRepository.check();
      if (user == null) {
        emit(AuthenticationUnauthenticatedState());
      } else {
        emit(AuthenticationSuccessState(user));
      }
    } catch (e) {
      emit(AuthenticationFailureState(e.toString()));
    }
  }
}
