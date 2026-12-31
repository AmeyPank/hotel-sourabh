import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/models.dart';

class PhoneOtpSession {
  final String phoneNumber;
  final String? verificationId;
  final ConfirmationResult? webConfirmation;
  final int? resendToken;

  const PhoneOtpSession({
    required this.phoneNumber,
    this.verificationId,
    this.webConfirmation,
    this.resendToken,
  });
}

/// Cross-platform Firebase Authentication wrapper supporting:
/// - Phone Number OTP (Web & Android)
/// - Google Sign-In (`google_sign_in` 7.x on Android, popup on Web)
/// - Anonymous Guest Sign-In (Skip step still creates a persistent Firebase UID)
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool _googleInitialized = false;

  AuthService();

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<void> _ensureGoogleInitialized() async {
    if (kIsWeb || _googleInitialized) return;
    await GoogleSignIn.instance.initialize();
    _googleInitialized = true;
  }

  AuthProviderType providerOf(User user) {
    if (user.isAnonymous) return AuthProviderType.anonymous;
    for (final info in user.providerData) {
      if (info.providerId == 'phone') return AuthProviderType.phone;
      if (info.providerId == 'google.com') return AuthProviderType.google;
    }
    if ((user.phoneNumber ?? '').isNotEmpty) return AuthProviderType.phone;
    return AuthProviderType.google;
  }

  /// Signs in with Google (Web popup avoids DWDS hangs & clientId meta config).
  Future<UserCredential> signInWithGoogle() async {
    if (kIsWeb) {
      final provider = GoogleAuthProvider();
      return _auth.signInWithPopup(provider);
    }

    await _ensureGoogleInitialized();
    final GoogleSignInAccount googleUser =
        await GoogleSignIn.instance.authenticate();
    final GoogleSignInAuthentication googleAuth = googleUser.authentication;

    final AuthCredential credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );
    return _auth.signInWithCredential(credential);
  }

  /// Sends an SMS OTP to [phoneNumber] (E.164 format, e.g. `+919850510610`).
  Future<PhoneOtpSession> sendPhoneOtp({
    required String phoneNumber,
    required void Function(UserCredential credential) onAutoVerified,
    required void Function(String message) onError,
    required void Function(PhoneOtpSession session) onCodeSent,
    int? forceResendingToken,
  }) async {
    if (kIsWeb) {
      final confirmation = await _auth.signInWithPhoneNumber(phoneNumber);
      final session = PhoneOtpSession(
        phoneNumber: phoneNumber,
        webConfirmation: confirmation,
      );
      onCodeSent(session);
      return session;
    }

    PhoneOtpSession? created;
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      forceResendingToken: forceResendingToken,
      verificationCompleted: (PhoneAuthCredential credential) async {
        try {
          final cred = await _auth.signInWithCredential(credential);
          onAutoVerified(cred);
        } catch (e) {
          onError(friendlyMessage(e));
        }
      },
      verificationFailed: (FirebaseAuthException e) {
        onError(friendlyMessage(e));
      },
      codeSent: (String verificationId, int? resendToken) {
        final session = PhoneOtpSession(
          phoneNumber: phoneNumber,
          verificationId: verificationId,
          resendToken: resendToken,
        );
        created = session;
        onCodeSent(session);
      },
      codeAutoRetrievalTimeout: (_) {},
    );

    return created ?? PhoneOtpSession(phoneNumber: phoneNumber);
  }

  /// Verifies the SMS [smsCode] for the active [session].
  Future<UserCredential> verifyPhoneOtp({
    required PhoneOtpSession session,
    required String smsCode,
  }) async {
    if (kIsWeb && session.webConfirmation != null) {
      return session.webConfirmation!.confirm(smsCode);
    }
    if (session.verificationId == null || session.verificationId!.isEmpty) {
      throw FirebaseAuthException(
        code: 'missing-verification-id',
        message: 'Verification session expired. Please request a new OTP.',
      );
    }
    final credential = PhoneAuthProvider.credential(
      verificationId: session.verificationId!,
      smsCode: smsCode,
    );
    return _auth.signInWithCredential(credential);
  }

  /// Anonymous sign-in used by the "Skip for now" button so every guest gets a unique UID in Firestore.
  Future<UserCredential> signInAsGuest() {
    return _auth.signInAnonymously();
  }

  Future<void> signOut() async {
    if (!kIsWeb && _googleInitialized) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {
        // Ignore if not signed in via Google on device.
      }
    }
    await _auth.signOut();
  }

  String friendlyMessage(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-phone-number':
          return 'Please enter a valid 10-digit mobile number.';
        case 'too-many-requests':
          return 'Too many attempts. Please wait a minute and try again.';
        case 'invalid-verification-code':
          return 'Incorrect OTP code. Please check and try again.';
        case 'session-expired':
          return 'OTP expired. Please request a new code.';
        case 'unauthorized-domain':
          return 'This domain is not authorized in Firebase Auth settings.';
        case 'operation-not-allowed':
          final detail = error.message;
          if (detail != null && detail.isNotEmpty) {
            return 'Sign-in blocked: $detail';
          }
          return 'This sign-in method is not enabled in Firebase Console yet.';
        case 'popup-closed-by-user':
        case 'cancelled-popup-request':
          return 'Sign-in was cancelled.';
        case 'network-request-failed':
          return 'Network error. Check your internet connection.';
        default:
          return error.message ?? 'Authentication failed (${error.code}).';
      }
    }
    return 'Sign-in failed. Please try again.';
  }
}
