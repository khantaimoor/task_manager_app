import '../../domain/repositories/auth_repository.dart';

/// Mock implementation suitable for development without a backend.
class MockAuthRepository implements AuthRepository {
  @override
  Future<String> signInWithGoogle() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return 'google_user_id';
  }

  @override
  Future<String> signInWithApple() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return 'apple_user_id';
  }

  @override
  Future<String> signInWithEmail(String email) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return email;
  }

  @override
  Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 200));
  }
}