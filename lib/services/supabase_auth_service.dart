import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_service.dart';

class SupabaseAuthService implements AuthService {
  final SupabaseClient _client = Supabase.instance.client;

  @override
  Future<bool> signUp({
    required String name,
    required String mobileNumber,
    required String password, // Optional or used for metadata if storing custom profile passwords
  }) async {
    try {
      // Trigger Supabase phone OTP for registration/sign-in
      await _client.auth.signInWithOtp(
        phone: '+91$mobileNumber', // Ensure format includes country code e.g. +91XXXXXXXXXX
        
        data: {
          'full_name': name,
          'mobile_number': '+91$mobileNumber',
        },
      );
      return true;
    } catch (e) {
      print('Sign up OTP send error: $e');
      return false;
    }
  }

  @override
  Future<bool> verifyOtp({
    required String mobileNumber,
    required String otp,
  }) async {
    try {
      final response = await _client.auth.verifyOTP(
        phone: '+91$mobileNumber',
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