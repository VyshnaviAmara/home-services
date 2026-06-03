import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/app_constants.dart';
import '../models/user_model.dart';

class AuthRemoteDatasource {
  AuthRemoteDatasource({
    required FirebaseAuth firebaseAuth,
    required FirebaseFirestore firestore,
  })  : _auth = firebaseAuth,
        _firestore = firestore;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  String? _verificationId;

  Future<void> sendOtp({required String phoneNumber}) async {
    final fullPhone = '${AppConstants.defaultCountryCode}$phoneNumber';
    final completer = Completer<void>();

    await _auth.verifyPhoneNumber(
      phoneNumber: fullPhone,
      verificationCompleted: (credential) async {
        await _auth.signInWithCredential(credential);
        if (!completer.isCompleted) completer.complete();
      },
      verificationFailed: (e) {
        if (!completer.isCompleted) {
          completer.completeError(
            FirebaseAuthException(
              code: e.code,
              message: e.message ?? 'Verification failed',
            ),
          );
        }
      },
      codeSent: (verificationId, _) {
        _verificationId = verificationId;
        if (!completer.isCompleted) completer.complete();
      },
      codeAutoRetrievalTimeout: (verificationId) {
        _verificationId = verificationId;
      },
      timeout: const Duration(seconds: 60),
    );

    await completer.future.timeout(
      const Duration(seconds: 65),
      onTimeout: () => throw FirebaseAuthException(
        code: 'timeout',
        message: 'Could not send OTP. Please try again.',
      ),
    );
  }

  String? get verificationId => _verificationId;

  Future<UserModel> verifyOtp({required String otp}) async {
    final verificationId = _verificationId;
    if (verificationId == null) {
      throw FirebaseAuthException(
        code: 'verification-id-missing',
        message: 'Please request OTP again.',
      );
    }

    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: otp,
    );

    final userCredential = await _auth.signInWithCredential(credential);
    final user = userCredential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-null',
        message: 'Authentication failed.',
      );
    }

    final phone = user.phoneNumber ?? '';
    final docRef = _firestore.collection(AppConstants.usersCollection).doc(user.uid);
    final doc = await docRef.get();

    if (!doc.exists) {
      final model = UserModel(id: user.uid, phoneNumber: phone);
      await docRef.set(model.toCreateMap(phone));
      return model;
    }

    return UserModel.fromFirestore(user.uid, doc.data()!);
  }

  Future<void> signOut() => _auth.signOut();

  User? get firebaseUser => _auth.currentUser;
}
