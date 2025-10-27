import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/sign_in_with_google_usecase.dart';
import '../../domain/usecases/sign_in_with_apple_usecase.dart';
import '../../domain/usecases/sign_in_with_email_usecase.dart';
import '../../domain/usecases/sign_out_usecase.dart';
import '../../../../core/error/error_handler.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final SignInWithGoogleUseCase _signInWithGoogleUseCase;
  final SignInWithAppleUseCase _signInWithAppleUseCase;
  final SignInWithEmailUseCase _signInWithEmailUseCase;
  final SignOutUseCase _signOutUseCase;

  AuthCubit(
    this._signInWithGoogleUseCase,
    this._signInWithAppleUseCase,
    this._signInWithEmailUseCase,
    this._signOutUseCase,
  ) : super(AuthInitial());

  Future<void> signInWithGoogle() async {
    emit(AuthLoading());
    try {
      final userId = await _signInWithGoogleUseCase();
      emit(Authenticated(userId));
    } catch (e, stackTrace) {
      ErrorHandler.logError('Google sign-in failed', e, stackTrace, 'AuthCubit.signInWithGoogle');
      emit(AuthError(ErrorHandler.getDisplayMessage(e)));
    }
  }

  Future<void> signInWithApple() async {
    emit(AuthLoading());
    try {
      final userId = await _signInWithAppleUseCase();
      emit(Authenticated(userId));
    } catch (e, stackTrace) {
      ErrorHandler.logError('Apple sign-in failed', e, stackTrace, 'AuthCubit.signInWithApple');
      emit(AuthError(ErrorHandler.getDisplayMessage(e)));
    }
  }

  Future<void> signInWithEmail(String email) async {
    emit(AuthLoading());
    try {
      final userId = await _signInWithEmailUseCase(email);
      emit(Authenticated(userId));
    } catch (e, stackTrace) {
      ErrorHandler.logError('Email sign-in failed', e, stackTrace, 'AuthCubit.signInWithEmail');
      emit(AuthError(ErrorHandler.getDisplayMessage(e)));
    }
  }

  Future<void> signOut() async {
    emit(AuthLoading());
    try {
      await _signOutUseCase();
      emit(Unauthenticated());
    } catch (e, stackTrace) {
      ErrorHandler.logError('Sign-out failed', e, stackTrace, 'AuthCubit.signOut');
      emit(AuthError(ErrorHandler.getDisplayMessage(e)));
    }
  }
}