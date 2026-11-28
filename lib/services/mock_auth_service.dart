import 'auth_service.dart';

class MockAuthService implements AuthService {
  final Map<String, String> _users = {}; // mobileNumber -> password

  @override
  Future<bool> signUp({
    required String name,
    required String mobileNumber,
    required String password,
  }) async {
    await Future.delayed(const Duration(seconds: 1));

    _users[mobileNumber] = password;
    return true;
  }

  @override
  Future<bool> verifyOtp({
    required String mobileNumber,
    required String otp,
  }) async {
    await Future.delayed(const Duration(seconds: 1));
    return true;
  }

  @override
  Future<bool> signIn({
    required String mobileNumber,
    required String password,
  }) async {
    await Future.delayed(const Duration(seconds: 1));

    // if (_users.containsKey(mobileNumber) && _users[mobileNumber] == password) {
    //   return true;
    // }
    return true;
    //throw Exception('Invalid mobile number or password');
  }

  @override
  Future<void> signOut() async {}
}
