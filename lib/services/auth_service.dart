import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../firebase_google_config.dart';
import '../firebase_options.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  bool _googleReady = false;

  FirebaseAuth get _auth => FirebaseAuth.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;
  bool get isSignedIn => currentUser != null;

  Future<void> ensureFirebaseReady() async {
    if (!DefaultFirebaseOptions.configured) {
      throw AuthFailure(
        'Firebase is not configured yet. Run setup and set configured = true.',
      );
    }
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  }

  Future<String?> getIdToken({bool forceRefresh = false}) async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return user.getIdToken(forceRefresh);
  }

  Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    await ensureFirebaseReady();
    final cleanedEmail = email.trim();
    final cleanedPassword = password.trim();
    _validateEmailPassword(cleanedEmail, cleanedPassword);

    final cred = await _auth.createUserWithEmailAndPassword(
      email: cleanedEmail,
      password: cleanedPassword,
    );
    if (displayName != null && displayName.trim().isNotEmpty) {
      await cred.user?.updateDisplayName(displayName.trim());
      await cred.user?.reload();
    }
    return cred;
  }

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await ensureFirebaseReady();
    final cleanedEmail = email.trim();
    final cleanedPassword = password.trim();
    _validateEmailPassword(cleanedEmail, cleanedPassword);

    return _auth.signInWithEmailAndPassword(
      email: cleanedEmail,
      password: cleanedPassword,
    );
  }

  Future<UserCredential> signInWithGoogle() async {
    await ensureFirebaseReady();
    await _ensureGoogleInitialized();

    if (!GoogleSignIn.instance.supportsAuthenticate()) {
      throw AuthFailure(
        'Google Sign-In is not available on this platform yet. Use email signup.',
      );
    }

    final account = await GoogleSignIn.instance.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw AuthFailure(
        'Google Sign-In did not return an ID token. Add SHA-1 in Firebase Console.',
      );
    }

    final credential = GoogleAuthProvider.credential(idToken: idToken);
    return _auth.signInWithCredential(credential);
  }

  Future<void> sendPasswordReset(String email) async {
    await ensureFirebaseReady();
    final cleaned = email.trim();
    if (!_isValidEmail(cleaned)) {
      throw AuthFailure('Enter a valid email address.');
    }
    await _auth.sendPasswordResetEmail(email: cleaned);
  }

  Future<void> signOut() async {
    try {
      await GoogleSignIn.instance.disconnect();
    } catch (_) {
      // Ignore if Google session was never started.
    }
    if (Firebase.apps.isNotEmpty) {
      await _auth.signOut();
    }
  }

  void _validateEmailPassword(String email, String password) {
    if (!_isValidEmail(email)) {
      throw AuthFailure('Enter a real email (not the placeholder).');
    }
    if (password.length < 6) {
      throw AuthFailure('Password should be at least 6 characters.');
    }
    if (email == 'you@email.com') {
      throw AuthFailure('Replace the placeholder email with your own.');
    }
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  }

  Future<void> _ensureGoogleInitialized() async {
    if (_googleReady) return;
    const fromEnv = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');
    final serverClientId =
        fromEnv.isNotEmpty ? fromEnv : kGoogleServerClientId;
    if (serverClientId.isEmpty) {
      throw AuthFailure(
        'Google Sign-In needs a Web client ID. '
        'Enable Google in Firebase Console → Authentication → Sign-in method, '
        'then run: node backend/scripts/setupGoogleSignIn.js',
      );
    }
    await GoogleSignIn.instance.initialize(serverClientId: serverClientId);
    _googleReady = true;
  }

  String mapError(Object error) {
    if (error is AuthFailure) return error.message;

    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'email-already-in-use':
          return 'An account already exists for that email.';
        case 'invalid-email':
          return 'Enter a valid email address.';
        case 'weak-password':
          return 'Password should be at least 6 characters.';
        case 'operation-not-allowed':
          return 'Email/Password sign-in is disabled in Firebase Console.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Email or password is incorrect.';
        case 'network-request-failed':
          return 'Network error. Check emulator/device internet.';
        case 'too-many-requests':
          return 'Too many attempts. Wait a moment and try again.';
        default:
          return error.message?.isNotEmpty == true
              ? error.message!
              : 'Authentication failed (${error.code}).';
      }
    }

    if (error is PlatformException) {
      return error.message?.isNotEmpty == true
          ? error.message!
          : 'Platform error (${error.code}).';
    }

    debugPrint('Auth error (${error.runtimeType}): $error');
    final text = error.toString();
    if (text.contains('No Firebase App')) {
      return 'Firebase did not start. Rebuild the app after google-services.json was added.';
    }
    if (text.contains('serverClientId') || text.contains('clientConfigurationError')) {
      return 'Google Sign-In is misconfigured. Do a full restart after updating google-services.json.';
    }
    if (text.contains('GoogleSignInException') && text.contains('canceled')) {
      return 'Google Sign-In was canceled.';
    }
    return text.replaceFirst('Exception: ', '');
  }
}

class AuthFailure implements Exception {
  AuthFailure(this.message);
  final String message;

  @override
  String toString() => message;
}
