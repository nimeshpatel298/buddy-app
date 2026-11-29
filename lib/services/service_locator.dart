import 'auth_service.dart';
import 'mock_auth_service.dart';
import 'service_manager_service.dart';
import 'supabase_auth_service.dart';


class ServiceLocator {
  static const bool useMock = false;

  static final AuthService _authService =
      useMock ? MockAuthService() : SupabaseAuthService();

  static final ServiceManagerService _serviceManager =
      useMock ? MockServiceManagerService() : SupabaseServiceManagerService();

  static AuthService get authService => _authService;
  static ServiceManagerService get serviceManager => _serviceManager;
}
