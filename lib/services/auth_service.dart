import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;
  
  User? get currentUser => _supabase.auth.currentUser;
  bool get isLoggedIn => currentUser != null;
  
  // Sign Up with better error handling
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': fullName},
        emailRedirectTo: null, // Don't require email confirmation for now
      );
      return response;
    } on AuthException catch (e) {
      // Re-throw with clearer message
      if (e.statusCode == '429') {
        throw Exception('Too many signup attempts. Please wait 10 minutes and try again.');
      } else if (e.message.contains('already registered')) {
        throw Exception('This email is already registered. Please login instead.');
      } else {
        throw Exception(e.message);
      }
    } catch (e) {
      throw Exception('Network error. Please check your internet connection.');
    }
  }
  
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      return response;
    } on AuthException catch (e) {
      if (e.message.contains('Invalid login credentials')) {
        throw Exception('Invalid email or password.');
      } else {
        throw Exception(e.message);
      }
    } catch (e) {
      throw Exception('Network error. Please check your internet connection.');
    }
  }
  
  Future<void> signOut() async {

    await _supabase.auth.signOut();
    
  }
  
  Future<void> resetPassword(String email) async {
    await _supabase.auth.resetPasswordForEmail(email);
  }
  
  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;
}


// ```

// ---

// ## 🎯 **After 10 Minutes:**

// ### **Test with ONE email only:**
// ```
// Name: Shah Khan
// Email: shah.test@example.com
// Password: test12345