import 'dart:async';

abstract class AuthService {
  Future<bool> signUp({required String name, required String mobileNumber, required String password});
  Future<bool> verifyOtp({required String mobileNumber, required String otp});
  Future<bool> signIn({required String mobileNumber, required String password});
  Future<void> signOut();
}