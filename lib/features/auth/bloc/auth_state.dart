import 'package:equatable/equatable.dart';

enum AuthStatus { initial, authenticated, unauthenticated, loading, error }

enum AuthStep { dob, email, verify, accountSetup, recovery, confirmed }

class AuthState extends Equatable {
  final AuthStatus status;
  final AuthStep step;
  final DateTime? dateOfBirth;
  final String? email;
  final String? username;
  final bool isLoading;
  final String? errorMessage;
  final bool isSuccess;

  const AuthState({
    this.status = AuthStatus.unauthenticated,
    this.step = AuthStep.dob,
    this.dateOfBirth,
    this.email,
    this.username,
    this.isLoading = false,
    this.errorMessage,
    this.isSuccess = false,
  });

  AuthState copyWith({
    AuthStatus? status,
    AuthStep? step,
    DateTime? dateOfBirth,
    String? email,
    String? username,
    bool? isLoading,
    String? errorMessage,
    bool? isSuccess,
  }) {
    return AuthState(
      status: status ?? this.status,
      step: step ?? this.step,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      email: email ?? this.email,
      username: username ?? this.username,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      isSuccess: isSuccess ?? this.isSuccess,
    );
  }

  @override
  List<Object?> get props => [
        status,
        step,
        dateOfBirth,
        email,
        username,
        isLoading,
        errorMessage,
        isSuccess,
      ];
}