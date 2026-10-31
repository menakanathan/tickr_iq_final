import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class SubmitRegistrationStep extends AuthEvent {
  final Map<String, dynamic> stepData;
  const SubmitRegistrationStep(this.stepData);

  @override
  List<Object?> get props => [stepData];
}

class CompleteAuthSession extends AuthEvent {}

class LogoutRequested extends AuthEvent {}
