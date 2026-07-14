import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roomverse_ai/domain/entities/user/user.dart';

enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error,
  needsVerification,
}

class AuthState {
  final AuthStatus status;
  final User? user;
  final String? errorMessage;
  final bool isLoading;
  final bool isEmailVerified;
  final String? verificationEmail;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.errorMessage,
    this.isLoading = false,
    this.isEmailVerified = false,
    this.verificationEmail,
  });

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    String? errorMessage,
    bool? isLoading,
    bool? isEmailVerified,
    String? verificationEmail,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage ?? this.errorMessage,
      isLoading: isLoading ?? this.isLoading,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      verificationEmail: verificationEmail ?? this.verificationEmail,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState());

  Future<bool> signUp({
    required String displayName,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    
    try {
      // TODO: Call actual auth service
      await Future.delayed(const Duration(seconds: 1));
      
      // Simulate OTP sent
      state = state.copyWith(
        status: AuthStatus.needsVerification,
        isLoading: false,
        verificationEmail: email,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        isLoading: false,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<bool> signIn({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    
    try {
      await Future.delayed(const Duration(seconds: 1));
      
      // Simulate successful login
      state = state.copyWith(
        status: AuthStatus.authenticated,
        isLoading: false,
        user: User(
          id: 'user_${DateTime.now().millisecondsSinceEpoch}',
          email: email,
          username: email.split('@')[0],
          displayName: email.split('@')[0],
          createdAt: DateTime.now(),
        ),
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        isLoading: false,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    
    try {
      await Future.delayed(const Duration(seconds: 1));
      
      state = state.copyWith(
        status: AuthStatus.authenticated,
        isLoading: false,
        user: User(
          id: 'google_${DateTime.now().millisecondsSinceEpoch}',
          email: 'user@gmail.com',
          username: 'google_user',
          displayName: 'Google User',
          avatarUrl: 'https://via.placeholder.com/150',
          createdAt: DateTime.now(),
        ),
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        isLoading: false,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<bool> signInWithApple() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    
    try {
      await Future.delayed(const Duration(seconds: 1));
      
      state = state.copyWith(
        status: AuthStatus.authenticated,
        isLoading: false,
        user: User(
          id: 'apple_${DateTime.now().millisecondsSinceEpoch}',
          email: 'user@icloud.com',
          username: 'apple_user',
          displayName: 'Apple User',
          createdAt: DateTime.now(),
        ),
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        isLoading: false,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<bool> signOut() async {
    state = state.copyWith(isLoading: true);
    
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      
      state = const AuthState(
        status: AuthStatus.unauthenticated,
        isLoading: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<void> sendOTP(String email, String type) async {
    state = state.copyWith(isLoading: true);
    await Future.delayed(const Duration(seconds: 1));
    state = state.copyWith(
      isLoading: false,
      verificationEmail: email,
    );
  }

  Future<bool> verifyOTP(String email, String otp, String type) async {
    state = state.copyWith(isLoading: true);
    await Future.delayed(const Duration(seconds: 1));
    
    state = state.copyWith(
      status: AuthStatus.authenticated,
      isLoading: false,
      isEmailVerified: true,
      user: User(
        id: 'user_${DateTime.now().millisecondsSinceEpoch}',
        email: email,
        username: email.split('@')[0],
        displayName: email.split('@')[0],
        createdAt: DateTime.now(),
      ),
    );
    return true;
  }

  Future<void> forgotPassword(String email) async {
    state = state.copyWith(isLoading: true);
    await Future.delayed(const Duration(seconds: 1));
    state = state.copyWith(isLoading: false);
  }

  Future<bool> resetPassword(String token, String newPassword) async {
    state = state.copyWith(isLoading: true);
    await Future.delayed(const Duration(seconds: 1));
    state = state.copyWith(isLoading: false);
    return true;
  }

  Future<bool> updateProfile({
    String? displayName,
    String? bio,
    String? avatarUrl,
  }) async {
    if (state.user == null) return false;
    
    state = state.copyWith(isLoading: true);
    await Future.delayed(const Duration(seconds: 1));
    
    state = state.copyWith(
      isLoading: false,
      user: state.user!.copyWith(
        displayName: displayName ?? state.user!.displayName,
        bio: bio ?? state.user!.bio,
        avatarUrl: avatarUrl ?? state.user!.avatarUrl,
      ),
    );
    return true;
  }

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }

  Future<bool> signInAsGuest() async {
    state = state.copyWith(isLoading: true);
    
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      
      state = state.copyWith(
        status: AuthStatus.authenticated,
        isLoading: false,
        user: User(
          id: 'guest_${DateTime.now().millisecondsSinceEpoch}',
          email: 'guest@roomverse.ai',
          username: 'guest_user',
          displayName: 'Guest User',
          createdAt: DateTime.now(),
        ),
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
      return false;
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});