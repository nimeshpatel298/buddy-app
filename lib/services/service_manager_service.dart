import 'dart:async';
import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/service_model.dart';

abstract class ServiceManagerService {
  List<ServiceDefinition> get availableServices;

  List<UserServiceEnrollment> getUserEnrollments(String mobileNumber);
  void optInService(String mobileNumber, String serviceId);
  void removeServiceDraft(String mobileNumber, String serviceId);
  void submitApplication(String mobileNumber, String serviceId);
  void pullBackToDraft(String mobileNumber, String serviceId);
  void completeTraining(String mobileNumber, String serviceId);
  List<Map<String, dynamic>> getIncomingGigs(String mobileNumber);

  Future<List<ServiceDefinition>> fetchEnabledServices();
  Future<List<UserServiceEnrollment>> fetchUserEnrollments(String providerId);
  Future<void> optInServiceAsync(String providerId, String serviceId);
  Future<void> removeServiceDraftAsync(String providerId, String serviceId);
  Future<void> submitApplicationAsync(String providerId, String serviceId);
  Future<void> pullBackToDraftAsync(String providerId, String serviceId);
  Future<void> completeTrainingAsync(String providerId, String serviceId);
}

class MockServiceManagerService implements ServiceManagerService {
  static final MockServiceManagerService _instance =
      MockServiceManagerService._internal();
  factory MockServiceManagerService() => _instance;
  MockServiceManagerService._internal();

  @override
  final List<ServiceDefinition> availableServices = [
    ServiceDefinition(
      id: 'pandit',
      name: 'Pandit',
      description: 'Perform religious rituals and ceremonies.',
      requiresServiceSpecificDocs: true,
      requiredDocTypes: ['Priest Certification / Reference Letter'],
      trainingModules: [
        'Module 1: Ritual Etiquette',
        'Module 2: Platform Safety Guidelines',
      ],
    ),
    ServiceDefinition(
      id: 'rto_agent',
      name: 'RTO Agent',
      description: 'Assist with vehicle registration and license paperwork.',
      requiresServiceSpecificDocs: true,
      requiredDocTypes: ['Valid Driving License / RTO Authorization ID'],
      trainingModules: [
        'Module 1: Document Verification Standards',
        'Module 2: Customer Privacy',
      ],
    ),
    ServiceDefinition(
      id: 'maid',
      name: 'Maid',
      description: 'Provide professional home cleaning and housekeeping.',
      requiresServiceSpecificDocs: false,
      requiredDocTypes: [],
      trainingModules: [
        'Module 1: Household Safety',
        'Module 2: Hygiene Standards',
      ],
    ),
    ServiceDefinition(
      id: 'dog_walker',
      name: 'Dog Walker',
      description: 'Provide safe pet walking and care services.',
      requiresServiceSpecificDocs: false,
      requiredDocTypes: [],
      trainingModules: [
        'Module 1: Animal Handling Safety',
        'Module 2: Emergency Response',
      ],
    ),
    ServiceDefinition(
      id: 'news_vendor',
      name: 'Newspaper Vendor',
      description: 'Deliver daily newspapers and periodicals.',
      requiresServiceSpecificDocs: false,
      requiredDocTypes: [],
      trainingModules: ['Module 1: Timely Delivery Routes'],
    ),
  ];

  final List<Map<String, dynamic>> _mockGigs = [
    {
      'id': 'gig_1',
      'serviceId': 'maid',
      'customerName': 'Priya Sharma',
      'serviceName': 'Maid (Deep Home Cleaning)',
      'location': 'Koregaon Park, Pune (2.4 km away)',
      'payout': '₹650',
      'time': 'Today, 4:00 PM',
    },
    {
      'id': 'gig_2',
      'serviceId': 'pandit',
      'customerName': 'Rajesh Verma',
      'serviceName': 'Pandit (Satyanarayan Puja)',
      'location': 'Viman Nagar, Pune (4.1 km away)',
      'payout': '₹2,100',
      'time': 'Tomorrow, 9:00 AM',
    },
  ];

  final Map<String, List<UserServiceEnrollment>> _userEnrollments = {};

  @override
  List<UserServiceEnrollment> getUserEnrollments(String mobileNumber) {
    if (!_userEnrollments.containsKey(mobileNumber) ||
        _userEnrollments[mobileNumber]!.isEmpty) {
      _userEnrollments[mobileNumber] = [
        UserServiceEnrollment(
          serviceId: 'pandit',
          status: ServiceState.waitingForApproval,
        ),
        UserServiceEnrollment(
          serviceId: 'maid',
          status: ServiceState.pendingTraining,
        ),
      ];
    }
    return _userEnrollments[mobileNumber]!;
  }

  @override
  void optInService(String mobileNumber, String serviceId) {
    final enrollments = getUserEnrollments(mobileNumber);
    if (!enrollments.any((e) => e.serviceId == serviceId)) {
      enrollments.add(
        UserServiceEnrollment(
          serviceId: serviceId,
          status: ServiceState.draft,
        ),
      );
    }
  }

  @override
  void removeServiceDraft(String mobileNumber, String serviceId) {
    final enrollments = getUserEnrollments(mobileNumber);
    final match = enrollments.where((e) => e.serviceId == serviceId).toList();
    if (match.isNotEmpty && match.first.status != ServiceState.draft) {
      throw StateError('Cannot remove service once submitted for approval.');
    }
    enrollments.removeWhere(
      (e) => e.serviceId == serviceId && e.status == ServiceState.draft,
    );
  }

  @override
  void submitApplication(String mobileNumber, String serviceId) {
    final enrollments = getUserEnrollments(mobileNumber);
    final enrollment = enrollments.firstWhere((e) => e.serviceId == serviceId);
    if (enrollment.status == ServiceState.draft) {
      enrollment.status = ServiceState.waitingForApproval;
    }
  }

  @override
  void pullBackToDraft(String mobileNumber, String serviceId) {
    final enrollments = getUserEnrollments(mobileNumber);
    final enrollment = enrollments.firstWhere((e) => e.serviceId == serviceId);
    if (enrollment.status == ServiceState.waitingForApproval) {
      enrollment.status = ServiceState.draft;
    }
  }

  @override
  void completeTraining(String mobileNumber, String serviceId) {
    final enrollments = getUserEnrollments(mobileNumber);
    final enrollment = enrollments.firstWhere((e) => e.serviceId == serviceId);
    if (enrollment.status == ServiceState.pendingTraining) {
      enrollment.status = ServiceState.active;
    }
  }

  @override
  List<Map<String, dynamic>> getIncomingGigs(String mobileNumber) {
    final userEnrollments = getUserEnrollments(mobileNumber);
    final activeServiceIds = userEnrollments
        .where((e) => e.status == ServiceState.active)
        .map((e) => e.serviceId)
        .toSet();

    return _mockGigs
        .where((g) => activeServiceIds.contains(g['serviceId']))
        .toList();
  }

  @override
  Future<List<ServiceDefinition>> fetchEnabledServices() async =>
      availableServices.where((s) => s.isEnabled).toList();

  @override
  Future<List<UserServiceEnrollment>> fetchUserEnrollments(
    String providerId,
  ) async =>
      getUserEnrollments(providerId);

  @override
  Future<void> optInServiceAsync(String providerId, String serviceId) async =>
      optInService(providerId, serviceId);

  @override
  Future<void> removeServiceDraftAsync(
    String providerId,
    String serviceId,
  ) async =>
      removeServiceDraft(providerId, serviceId);

  @override
  Future<void> submitApplicationAsync(
    String providerId,
    String serviceId,
  ) async =>
      submitApplication(providerId, serviceId);

  @override
  Future<void> pullBackToDraftAsync(
    String providerId,
    String serviceId,
  ) async =>
      pullBackToDraft(providerId, serviceId);

  @override
  Future<void> completeTrainingAsync(
    String providerId,
    String serviceId,
  ) async =>
      completeTraining(providerId, serviceId);
}

class SupabaseServiceManagerService implements ServiceManagerService {
  static final SupabaseServiceManagerService _instance =
      SupabaseServiceManagerService._internal();
  factory SupabaseServiceManagerService() => _instance;
  SupabaseServiceManagerService._internal();

  static final RegExp _uuidRegex = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  final SupabaseClient _client = Supabase.instance.client;
  List<ServiceDefinition> _cachedServices = [];
  final Map<String, List<UserServiceEnrollment>> _cachedEnrollments = {};

  /// Produces a valid version-4-formatted UUID deterministically from any
  /// string (such as a mobile number) when Supabase Auth cannot create a user.
  String _fallbackUuidFromKey(String key) {
    final bytes = utf8.encode(key);
    var hash1 = 0x811c9dc5;
    var hash2 = 0x01000193;
    for (var i = 0; i < bytes.length; i++) {
      final b = bytes[i];
      hash1 ^= b;
      hash1 = (hash1 * 0x01000193) & 0xffffffff;
      hash2 = ((hash2 ^ (b + i)) * 0x85ebca6b) & 0xffffffff;
    }

    final p1 = hash1.toRadixString(16).padLeft(8, '0');
    final p2 = ((hash2 >> 16) & 0xffff).toRadixString(16).padLeft(4, '0');
    final p3 = (0x4000 | (hash2 & 0x0fff)).toRadixString(16).padLeft(4, '0');
    final p4 = (0x8000 | ((hash1 >> 16) & 0x3fff))
        .toRadixString(16)
        .padLeft(4, '0');
    final p5 = ((hash1 & 0xffff).toRadixString(16).padLeft(4, '0')) +
        ((hash2 & 0xffffffff).toRadixString(16).padLeft(8, '0'));

    return '$p1-$p2-$p3-$p4-${p5.substring(0, 12)}';
  }

  /// Returns an existing authenticated UUID without triggering signInAnonymously
  /// during read-only browsing.
  String? _existingProviderUuid(String candidateId) {
    final existingUid = _client.auth.currentUser?.id;
    if (existingUid != null && _uuidRegex.hasMatch(existingUid)) {
      return existingUid;
    }
    if (_uuidRegex.hasMatch(candidateId)) {
      return candidateId;
    }
    return null;
  }

  Future<String> _ensureProviderUuid(String candidateId) async {
    final existing = _existingProviderUuid(candidateId);
    if (existing != null) return existing;

    try {
      final authResponse = await _client.auth.signInAnonymously(
        data: {'mobile_number': candidateId},
      );
      final uid = authResponse.user?.id;
      if (uid != null && _uuidRegex.hasMatch(uid)) {
        return uid;
      }
    } catch (_) {
      // Fallback below when Supabase Auth returns 500 during anonymous sign-in.
    }

    return _fallbackUuidFromKey(candidateId);
  }

  @override
  List<ServiceDefinition> get availableServices =>
      List.unmodifiable(_cachedServices);

  @override
  List<UserServiceEnrollment> getUserEnrollments(String mobileNumber) =>
      List.unmodifiable(_cachedEnrollments[mobileNumber] ?? []);

  @override
  void optInService(String mobileNumber, String serviceId) {
    unawaited(optInServiceAsync(mobileNumber, serviceId));
  }

  @override
  void removeServiceDraft(String mobileNumber, String serviceId) {
    unawaited(removeServiceDraftAsync(mobileNumber, serviceId));
  }

  @override
  void submitApplication(String mobileNumber, String serviceId) {
    unawaited(submitApplicationAsync(mobileNumber, serviceId));
  }

  @override
  void pullBackToDraft(String mobileNumber, String serviceId) {
    unawaited(pullBackToDraftAsync(mobileNumber, serviceId));
  }

  @override
  void completeTraining(String mobileNumber, String serviceId) {
    unawaited(completeTrainingAsync(mobileNumber, serviceId));
  }

  @override
  List<Map<String, dynamic>> getIncomingGigs(String mobileNumber) => [];

  @override
  Future<List<ServiceDefinition>> fetchEnabledServices() async {
    final response = await _client
        .from('services')
        .select('*')
        .eq('is_enabled', true)
        .order('name', ascending: true);

    _cachedServices = (response as List)
        .map((row) => ServiceDefinition.fromMap(Map<String, dynamic>.from(row)))
        .toList();
    return availableServices;
  }

  @override
  Future<List<UserServiceEnrollment>> fetchUserEnrollments(
    String providerId,
  ) async {
    final effectiveProviderId =
        _existingProviderUuid(providerId) ?? _fallbackUuidFromKey(providerId);

    final response = await _client
        .from('provider_enrollments')
        .select('*')
        .eq('provider_id', effectiveProviderId);

    final list = (response as List)
        .map(
          (row) =>
              UserServiceEnrollment.fromMap(Map<String, dynamic>.from(row)),
        )
        .toList();
    _cachedEnrollments[providerId] = list;
    return List.unmodifiable(list);
  }

  @override
  Future<void> optInServiceAsync(String providerId, String serviceId) async {
    final effectiveProviderId = await _ensureProviderUuid(providerId);

    await _client.from('provider_enrollments').upsert(
      {
        'provider_id': effectiveProviderId,
        'service_id': serviceId,
        'status': UserServiceEnrollment.statusToDb(ServiceState.draft),
      },
      onConflict: 'provider_id,service_id',
    );
    await fetchUserEnrollments(providerId);
  }

  @override
  Future<void> removeServiceDraftAsync(
    String providerId,
    String serviceId,
  ) async {
    final effectiveProviderId = await _ensureProviderUuid(providerId);

    await _client
        .from('provider_enrollments')
        .delete()
        .eq('provider_id', effectiveProviderId)
        .eq('service_id', serviceId)
        .eq('status', UserServiceEnrollment.statusToDb(ServiceState.draft));
    await fetchUserEnrollments(providerId);
  }

  @override
  Future<void> submitApplicationAsync(
    String providerId,
    String serviceId,
  ) async {
    await _transitionStatus(
      providerId: providerId,
      serviceId: serviceId,
      fromState: ServiceState.draft,
      toState: ServiceState.waitingForApproval,
    );
  }

  @override
  Future<void> pullBackToDraftAsync(
    String providerId,
    String serviceId,
  ) async {
    await _transitionStatus(
      providerId: providerId,
      serviceId: serviceId,
      fromState: ServiceState.waitingForApproval,
      toState: ServiceState.draft,
    );
  }

  @override
  Future<void> completeTrainingAsync(
    String providerId,
    String serviceId,
  ) async {
    await _transitionStatus(
      providerId: providerId,
      serviceId: serviceId,
      fromState: ServiceState.pendingTraining,
      toState: ServiceState.active,
    );
  }

  Future<void> _transitionStatus({
    required String providerId,
    required String serviceId,
    required ServiceState fromState,
    required ServiceState toState,
  }) async {
    final effectiveProviderId = await _ensureProviderUuid(providerId);

    await _client
        .from('provider_enrollments')
        .update({'status': UserServiceEnrollment.statusToDb(toState)})
        .eq('provider_id', effectiveProviderId)
        .eq('service_id', serviceId)
        .eq('status', UserServiceEnrollment.statusToDb(fromState));

    await fetchUserEnrollments(providerId);
  }
}