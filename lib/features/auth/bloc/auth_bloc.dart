import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(const AuthState()) {
    on<SubmitRegistrationStep>((event, emit) {
      if (state.onboardingStep < 6) {
        emit(state.copyWith(
          onboardingStep: state.onboardingStep + 1,
          status: AuthStatus.inRegistration,
        ));
      } else {
        emit(state.copyWith(status: AuthStatus.authenticated));
      }
    });

    on<CompleteAuthSession>((event, emit) {
      emit(state.copyWith(status: AuthStatus.authenticated));
    });

    on<LogoutRequested>((event, emit) {
      emit(const AuthState(status: AuthStatus.unauthenticated));
    });
  }
}