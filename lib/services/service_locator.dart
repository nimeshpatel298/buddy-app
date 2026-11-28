import 'auth_service.dart';
import 'mock_auth_service.dart';
import 'service_manager_service.dart';
import 'supabase_auth_service.dart';

class ServiceLocator {
  static final ServiceManagerService serviceManager = ServiceManagerService();

  // Switch to the real backend after non-OTP signup is available.
  static const bool useMock = true;
  static final AuthService _authService = useMock
      ? MockAuthService()
      : SupabaseAuthService();

  static AuthService get authService {
    return _authService;
  }
}
