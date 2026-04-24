import 'dart:async';
import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dinedrop/models/models.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:stacked/stacked.dart';

class AuthService with ListenableServiceMixin {
  AuthService() {
    listenToReactiveValues([_currentUser, _isOtpSending]);
    _auth.authStateChanges().listen(_handleAuthStateChanged);
  }

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  final ReactiveValue<UserProfile?> _currentUser = ReactiveValue<UserProfile?>(null);
  final ReactiveValue<bool> _isOtpSending = ReactiveValue<bool>(false);

  int? _forceResendingToken;
  String? _verificationId;
  String? _pendingPhone;

  UserProfile? get currentUser => _currentUser.value;
  bool get isLoggedIn => _auth.currentUser != null;
  bool get isOtpSending => _isOtpSending.value;
  String? get pendingPhone => _pendingPhone;

  Future<void> initialise() async {
    await _handleAuthStateChanged(_auth.currentUser);
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth
        .signInWithEmailAndPassword(
          email: email.trim(),
          password: password.trim(),
        )
        .timeout(const Duration(seconds: 20));
    await _syncUserProfile(
      firebaseUser: credential.user,
      emailOverride: email.trim(),
    );
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final credential = await _auth
        .createUserWithEmailAndPassword(
          email: email.trim(),
          password: password.trim(),
        )
        .timeout(const Duration(seconds: 20));

    await credential.user?.updateDisplayName(name.trim());
    await _syncUserProfile(
      firebaseUser: credential.user,
      nameOverride: name.trim(),
      emailOverride: email.trim(),
      phoneOverride: phone.trim(),
    );
  }

  Future<void> sendOtp(String phoneNumber) async {
    _isOtpSending.value = true;
    final completer = Completer<void>();

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber.trim(),
        forceResendingToken: _forceResendingToken,
        verificationCompleted: (credential) async {
          await _signInWithPhoneCredential(credential, phoneNumber.trim());
          if (!completer.isCompleted) {
            completer.complete();
          }
        },
        verificationFailed: (exception) {
          if (!completer.isCompleted) {
            completer.completeError(exception);
          }
        },
        codeSent: (verificationId, resendToken) {
          _verificationId = verificationId;
          _pendingPhone = phoneNumber.trim();
          _forceResendingToken = resendToken;
          if (!completer.isCompleted) {
            completer.complete();
          }
        },
        codeAutoRetrievalTimeout: (verificationId) {
          _verificationId = verificationId;
        },
      );
      await completer.future;
    } finally {
      _isOtpSending.value = false;
    }
  }

  Future<void> verifyOtp({
    required String code,
  }) async {
    final verificationId = _verificationId;
    final phone = _pendingPhone;
    if (verificationId == null || phone == null) {
      throw FirebaseAuthException(
        code: 'missing-verification-id',
        message: 'Please request a fresh OTP and try again.',
      );
    }

    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: code.trim(),
    );
    await _signInWithPhoneCredential(credential, phone);
  }

  Future<UserCredential> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) {
      throw FirebaseAuthException(
        code: 'google-sign-in-cancelled',
        message: 'Google sign-in was cancelled.',
      );
    }

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final result = await _auth.signInWithCredential(credential).timeout(
          const Duration(seconds: 20),
        );
    await _syncUserProfile(firebaseUser: result.user);
    return result;
  }

  Future<void> forgotPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> logout() async {
    await _auth.signOut();
    await _googleSignIn.signOut();
    _currentUser.value = null;
    _verificationId = null;
    _pendingPhone = null;
  }

  Future<void> _signInWithPhoneCredential(
    PhoneAuthCredential credential,
    String phoneNumber,
  ) async {
    final result = await _auth.signInWithCredential(credential).timeout(
          const Duration(seconds: 20),
        );
    await _syncUserProfile(
      firebaseUser: result.user,
      phoneOverride: phoneNumber,
    );
  }

  Future<void> _handleAuthStateChanged(User? firebaseUser) async {
    if (firebaseUser == null) {
      _currentUser.value = null;
      return;
    }

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .get()
          .timeout(const Duration(seconds: 8));
      if (snapshot.exists && snapshot.data() != null) {
        _currentUser.value = UserProfile.fromMap(snapshot.data()!);
        return;
      }
    } catch (error, stackTrace) {
      log('User profile fetch skipped', error: error, stackTrace: stackTrace);
    }

    await _syncUserProfile(firebaseUser: firebaseUser);
  }

  Future<void> _syncUserProfile({
    required User? firebaseUser,
    String? nameOverride,
    String? emailOverride,
    String? phoneOverride,
  }) async {
    if (firebaseUser == null) {
      return;
    }

    final profile = UserProfile(
      id: firebaseUser.uid,
      name: nameOverride ??
          firebaseUser.displayName ??
          (emailOverride ?? firebaseUser.email ?? 'DineDrop User').split('@').first,
      email: emailOverride ?? firebaseUser.email ?? '',
      phone: phoneOverride ?? firebaseUser.phoneNumber ?? '',
      photoUrl: firebaseUser.photoURL ?? '',
      createdAt: DateTime.now(),
      addresses: _demoAddresses,
    );

    _currentUser.value = profile;
    try {
      await _firestore
          .collection('users')
          .doc(profile.id)
          .set(
            profile.toMap(),
            SetOptions(merge: true),
          )
          .timeout(const Duration(seconds: 8));
    } catch (error, stackTrace) {
      log('User profile sync skipped', error: error, stackTrace: stackTrace);
    }
  }
}

const _demoAddresses = [
  Address(
    id: 'home',
    label: 'Home',
    line1: '220 Market Street',
    city: 'San Francisco',
    latitude: 37.7936,
    longitude: -122.3965,
  ),
  Address(
    id: 'work',
    label: 'Studio',
    line1: '525 Howard Street',
    city: 'San Francisco',
    latitude: 37.7883,
    longitude: -122.3960,
  ),
];
