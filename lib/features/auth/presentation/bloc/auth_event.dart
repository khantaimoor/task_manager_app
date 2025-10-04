import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object> get props => [];
}

class SignInWithGoogle extends AuthEvent {}

class SignInWithApple extends AuthEvent {}

class SignInWithEmail extends AuthEvent {
  final String email;

  const SignInWithEmail(this.email);

  @override
  List<Object> get props => [email];
}

class SignOut extends AuthEvent {}