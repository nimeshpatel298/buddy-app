import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_service.dart';

class SupabaseAuthService implements AuthService {
  final SupabaseClient _client = Supabase.instance.client;

  @override
  Future<bool> signUp({
    required String name,
    required String mobileNumber,
    required String password,
  }) async {
    final phone = _formatIndianPhoneNumber(mobileNumber);
    final response = await _client.auth.signUp(
      phone: phone,
      password: password,
      data: {'full_name': name, 'mobile_number': phone},
    );
    return response.user != null;
  }

  @override
  Future<bool> verifyOtp({
    required String mobileNumber,
    required String otp,
  }) async {
    try {
      final response = await _client.auth.verifyOTP(
        phone: _formatIndianPhoneNumber(mobileNumber),
        token: otp,
        type: OtpType.sms,
      );
      return response.session != null;
    } catch (e) {
      print('OTP Verification error: $e');
      return false;
    }
  }

  @override
  Future<bool> signIn({
    required String mobileNumber,
    required String password,
  }) async {
    try {
      // For phone auth, signing in also uses OTP trigger
      //await _client.auth.signInWithOtp(phone: mobileNumber);
      return true;
    } catch (e) {
      print('Sign in OTP error: $e');
      return false;
    }
  }

  @override
  Future<void> signOut() async {
    await _client.auth.signOut();
  }
}

String _formatIndianPhoneNumber(String input) {
  final digits = input.replaceAll(RegExp(r'\D'), '');
  if (digits.length == 10) return '+91$digits';
  if (digits.length == 12 && digits.startsWith('91')) return '+$digits';
  throw const FormatException('Enter a valid 10-digit Indian mobile number.');
}
