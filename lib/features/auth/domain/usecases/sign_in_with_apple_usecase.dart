import '../repositories/auth_repository.dart';

class SignInWithAppleUseCase {
  final AuthRepository repository;
  SignInWithAppleUseCase(this.repository);

  Future<String> call() => repository.signInWithApple();
}