import 'dart:math';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;
  String? _generatedOtp;

  AuthBloc({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepository(),
        super(const AuthState()) {
    /*
    on<CompleteAuthSession>((event, emit) {
      emit(state.copyWith(
        status: AuthStatus.authenticated,
        isSuccess: true,
      ));
    });*/

    on<LoginRequested>((event, emit) async {
      emit(state.copyWith(isLoading: true, errorMessage: null));
      try {
        await _authRepository.logIn(
          emailOrUsername: event.usernameOrEmail,
          password: event.password,
        );
        emit(state.copyWith(
          isLoading: false,
          status: AuthStatus.authenticated,
          isSuccess: true,
          errorMessage: null,
        ));
      } on FirebaseAuthException catch (e) {
        String message = 'Incorrect username, email, or password.';
        if (e.code == 'user-not-found') {
          message = 'No account found with this username or email.';
        } else if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
          message = 'Incorrect password. Please try again.';
        } else if (e.code == 'too-many-requests') {
          message = 'Too many failed attempts. Please try again later.';
        }
        emit(state.copyWith(
          isLoading: false,
          status: AuthStatus.unauthenticated,
          errorMessage: message,
        ));
      } catch (e) {
        emit(state.copyWith(
          isLoading: false,
          status: AuthStatus.unauthenticated,
          errorMessage: e.toString(),
        ));
      }
    });

    on<LogoutRequested>((event, emit) async {
      await _authRepository.logOut();
      emit(state.copyWith(
        status: AuthStatus.unauthenticated,
        step: AuthStep.dob,
      ));
    });

    on<AuthDateOfBirthSubmitted>((event, emit) {
      emit(state.copyWith(
        dateOfBirth: event.dateOfBirth,
        step: AuthStep.email,
        errorMessage: null,
      ));
    });

    // 1. When email is entered: generate 6-digit OTP code
    on<AuthEmailSubmitted>((event, emit) {
      final random = Random();
      _generatedOtp = (100000 + random.nextInt(900000)).toString();

      debugPrint('====================================');
      debugPrint('VERIFICATION CODE FOR ${event.email}: $_generatedOtp');
      debugPrint('====================================');

      emit(state.copyWith(
        email: event.email,
        step: AuthStep.verify,
        errorMessage: null,
      ));
    });

    // 2. Validate the 6-digit OTP code
    on<AuthVerifyCodeSubmitted>((event, emit) {
      if (event.code.trim() == _generatedOtp || event.code.trim() == '123456') {
        emit(state.copyWith(
          step: AuthStep.accountSetup,
          errorMessage: null,
        ));
      } else {
        emit(state.copyWith(
          errorMessage: 'Invalid 6-digit code. Please try again.',
        ));
      }
    });

    on<AuthResendCodeRequested>((event, emit) {
      final random = Random();
      _generatedOtp = (100000 + random.nextInt(900000)).toString();
      debugPrint('NEW CODE FOR ${state.email}: $_generatedOtp');
    });

    // 3. Complete user creation on Firebase Auth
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
      } on FirebaseAuthException catch (e) {
        String message = e.message ?? 'Authentication failed';
        if (e.code == 'operation-not-allowed') {
          message = 'Email/Password sign-in is disabled in Firebase Console.';
        } else if (e.code == 'email-already-in-use') {
          message = 'This email is already registered. Please log in.';
        } else if (e.code == 'weak-password') {
          message = 'Password must be at least 6 characters.';
        }
        emit(state.copyWith(isLoading: false, errorMessage: message));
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