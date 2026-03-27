import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email'],
  );

  // Sign in with Google
  static Future<GoogleSignInAccount?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? account = await _googleSignIn.signIn();
      return account;
    } catch (error) {
      print('Error signing in with Google: $error');
      return null;
    }
  }

  // Sign out from Google
  static Future<void> signOutGoogle() async {
    try {
      await _googleSignIn.signOut();
    } catch (error) {
      print('Error signing out from Google: $error');
    }
  }

  // Check if user is signed in with Google
  static Future<bool> isSignedInWithGoogle() async {
    return await _googleSignIn.isSignedIn();
  }

  // Get current Google user
  static Future<GoogleSignInAccount?> getCurrentUser() async {
    return await _googleSignIn.currentUser;
  }

  // Get Google authentication tokens
  static Future<GoogleSignInAuthentication?> getGoogleAuthTokens() async {
    try {
      final GoogleSignInAccount? googleUser =
          await _googleSignIn.signInSilently();
      if (googleUser != null) {
        final GoogleSignInAuthentication googleAuth =
            await googleUser.authentication;
        return googleAuth;
      }
      return null;
    } catch (error) {
      print('Error getting Google auth tokens: $error');
      return null;
    }
  }

  // Link Google account to existing user
  static Future<GoogleSignInAccount?> linkGoogleAccount() async {
    try {
      // Force sign out first to ensure user can select account
      await _googleSignIn.signOut();

      // Then sign in again
      final GoogleSignInAccount? account = await _googleSignIn.signIn();
      return account;
    } catch (error) {
      print('Error linking Google account: $error');
      return null;
    }
  }

  // Unlink Google account
  static Future<void> unlinkGoogleAccount() async {
    try {
      await _googleSignIn.signOut();
    } catch (error) {
      print('Error unlinking Google account: $error');
    }
  }

  // Get Google user ID token for API authentication
  static Future<String?> getGoogleIdToken() async {
    try {
      final GoogleSignInAuthentication? googleAuth =
          await getGoogleAuthTokens();
      return googleAuth?.idToken;
    } catch (error) {
      print('Error getting Google ID token: $error');
      return null;
    }
  }

  // Get Google access token for API authentication
  static Future<String?> getGoogleAccessToken() async {
    try {
      final GoogleSignInAuthentication? googleAuth =
          await getGoogleAuthTokens();
      return googleAuth?.accessToken;
    } catch (error) {
      print('Error getting Google access token: $error');
      return null;
    }
  }
}
