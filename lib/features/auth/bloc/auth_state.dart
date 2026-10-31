import 'package:equatable/equatable.dart';

enum AuthStatus { unauthenticated, inRegistration, authenticated }

class AuthState extends Equatable {
  final AuthStatus status;
  final int onboardingStep;
  final String? email;
  final String? username;

  const AuthState({
    this.status = AuthStatus.unauthenticated,
    this.onboardingStep = 1,
    this.email,
    this.username,
  });

  AuthState copyWith({
    AuthStatus? status,
    int? onboardingStep,
    String? email,
    String? username,
  }) {
    return AuthState(
      status: status ?? this.status,
      onboardingStep: onboardingStep ?? this.onboardingStep,
      email: email ?? this.email,
      username: username ?? this.username,
    );
  }

  @override
  List<Object?> get props => [status, onboardingStep, email, username];
}