import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

/// Restored legacy events
//class CompleteAuthSession extends AuthEvent {}

class LoginRequested extends AuthEvent {
  final String usernameOrEmail;
  final String password;

  const LoginRequested({
    required this.usernameOrEmail,
    required this.password,
  });

  @override
  List<Object?> get props => [usernameOrEmail, password];
}

class LogoutRequested extends AuthEvent {}

/// New registration & recovery flow events
class AuthDateOfBirthSubmitted extends AuthEvent {
  final DateTime dateOfBirth;
  const AuthDateOfBirthSubmitted(this.dateOfBirth);
  @override
  List<Object?> get props => [dateOfBirth];
}

class AuthEmailSubmitted extends AuthEvent {
  final String email;
  const AuthEmailSubmitted(this.email);
  @override
  List<Object?> get props => [email];
}

class AuthVerifyCodeSubmitted extends AuthEvent {
  final String code;
  const AuthVerifyCodeSubmitted(this.code);
  @override
  List<Object?> get props => [code];
}

class AuthResendCodeRequested extends AuthEvent {}

class AuthAccountSetupSubmitted extends AuthEvent {
  final String username;
  final String password;
  const AuthAccountSetupSubmitted({required this.username, required this.password});
  @override
  List<Object?> get props => [username, password];
}

class AuthRecoveryRequested extends AuthEvent {
  final String email;
  const AuthRecoveryRequested(this.email);
  @override
  List<Object?> get props => [email];
}

class AuthPasswordResetSubmitted extends AuthEvent {
  final String newPassword;
  const AuthPasswordResetSubmitted(this.newPassword);
  @override
  List<Object?> get props => [newPassword];
}