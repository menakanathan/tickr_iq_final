import 'package:flutter_bloc/flutter_bloc.dart';
import '../repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;

  AuthBloc({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepository(),
        super(const AuthState()) {
    // Legacy support for login_view and settings
    on<CompleteAuthSession>((event, emit) {
      emit(state.copyWith(
        status: AuthStatus.authenticated,
        isSuccess: true,
      ));
    });

    on<LogoutRequested>((event, emit) async {
      await _authRepository.logOut();
      emit(state.copyWith(
        status: AuthStatus.unauthenticated,
        step: AuthStep.dob,
      ));
    });

    // Registration flow handlers
    on<AuthDateOfBirthSubmitted>((event, emit) {
      emit(state.copyWith(
        dateOfBirth: event.dateOfBirth,
        step: AuthStep.email,
      ));
    });

    on<AuthEmailSubmitted>((event, emit) {
      emit(state.copyWith(
        email: event.email,
        step: AuthStep.verify,
      ));
    });

    on<AuthVerifyCodeSubmitted>((event, emit) {
      emit(state.copyWith(step: AuthStep.accountSetup));
    });

    on<AuthResendCodeRequested>((event, emit) async {
      await _authRepository.resendVerificationEmail();
    });

    on<AuthAccountSetupSubmitted>((event, emit) async {
      emit(state.copyWith(isLoading: true, errorMessage: null));
      try {
        await _authRepository.registerWithEmailAndPassword(
          email: state.email!,
          password: event.password,
          username: event.username,
          dateOfBirth: state.dateOfBirth ?? DateTime.now(),
        );
        emit(state.copyWith(
          isLoading: false,
          username: event.username,
          status: AuthStatus.authenticated,
          step: AuthStep.confirmed,
        ));
      } catch (e) {
        emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
      }
    });

    on<AuthRecoveryRequested>((event, emit) async {
      emit(state.copyWith(isLoading: true, errorMessage: null));
      try {
        final username = await _authRepository.getUsernameForEmail(event.email);
        await _authRepository.sendPasswordReset(event.email);
        emit(state.copyWith(
          isLoading: false,
          email: event.email,
          username: username ?? 'User',
          step: AuthStep.recovery,
        ));
      } catch (e) {
        emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
      }
    });
  }
}