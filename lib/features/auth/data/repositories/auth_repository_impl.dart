import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/services/session_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDatasource remoteDatasource,
    required SessionService sessionService,
  })  : _remote = remoteDatasource,
        _session = sessionService;

  final AuthRemoteDatasource _remote;
  final SessionService _session;

  @override
  String? get currentUserId => _remote.firebaseUser?.uid;

  @override
  Future<void> sendOtp({required String phoneNumber}) async {
    try {
      await _remote.sendOtp(phoneNumber: phoneNumber);
    } catch (e) {
      if (e is AuthFailure) rethrow;
      throw AuthFailure(_mapError(e));
    }
  }

  @override
  Future<UserEntity> verifyOtp({
    required String verificationId,
    required String otp,
  }) async {
    try {
      final user = await _remote.verifyOtp(otp: otp);
      await _session.saveSession(
        userId: user.id,
        phone: user.phoneNumber,
      );
      return user;
    } catch (e) {
      if (e is AuthFailure) rethrow;
      throw AuthFailure(_mapError(e));
    }
  }

  @override
  Future<void> signOut() async {
    await _remote.signOut();
    await _session.clearSession();
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    final fbUser = _remote.firebaseUser;
    if (fbUser != null) {
      return UserModel(
        id: fbUser.uid,
        phoneNumber: fbUser.phoneNumber ?? _session.phone ?? '',
      );
    }
    if (_session.hasSession) {
      return UserEntity(
        id: _session.userId!,
        phoneNumber: _session.phone ?? '',
      );
    }
    return null;
  }

  String _mapError(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-verification-code':
          return 'Invalid OTP. Please try again.';
        case 'session-expired':
          return 'OTP expired. Please request a new one.';
        case 'too-many-requests':
          return 'Too many attempts. Please wait and try again.';
        case 'operation-not-allowed':
        case '17006':
          return e.message ??
              'Phone sign-in is disabled or SMS is not enabled for your region (+91). '
                  'Check Firebase Console → Authentication → Sign-in method → Phone.';
        default:
          if (e.message != null && e.message!.isNotEmpty) {
            return e.message!;
          }
      }
    }

    final message = e.toString();
    if (message.contains('invalid-verification-code')) {
      return 'Invalid OTP. Please try again.';
    }
    if (message.contains('session-expired')) {
      return 'OTP expired. Please request a new one.';
    }
    if (message.contains('too-many-requests')) {
      return 'Too many attempts. Please wait and try again.';
    }
    if (message.contains('operation-not-allowed') ||
        message.contains('17006') ||
        message.contains('region enabled')) {
      return 'SMS is not enabled for India (+91) in Firebase. '
          'Open Firebase Console → Authentication → Settings → SMS region policy.';
    }
    return 'Authentication failed. Please try again.';
  }
}
