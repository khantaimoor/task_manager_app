abstract class AuthRepository {
  Future<String> signInWithGoogle();
  Future<String> signInWithApple();
  Future<String> signInWithEmail(String email);
  Future<void> signOut();
}