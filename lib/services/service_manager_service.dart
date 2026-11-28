import '../../models/service_model.dart';

class ServiceManagerService {
  // Singleton pattern so data persists across page navigation in memory
  static final ServiceManagerService _instance = ServiceManagerService._internal();
  factory ServiceManagerService() => _instance;
  ServiceManagerService._internal();

  final List<ServiceDefinition> availableServices = [
    ServiceDefinition(
      id: 'pandit',
      name: 'Pandit',
      description: 'Perform religious rituals and ceremonies.',
      requiresServiceSpecificDocs: true,
      requiredDocTypes: ['Priest Certification / Reference Letter'],
      trainingModules: ['Module 1: Ritual Etiquette', 'Module 2: Platform Safety Guidelines'],
    ),
    ServiceDefinition(
      id: 'rto_agent',
      name: 'RTO Agent',
      description: 'Assist with vehicle registration and license paperwork.',
      requiresServiceSpecificDocs: true,
      requiredDocTypes: ['Valid Driving License / RTO Authorization ID'],
      trainingModules: ['Module 1: Document Verification Standards', 'Module 2: Customer Privacy'],
    ),
    ServiceDefinition(
      id: 'maid',
      name: 'Maid',
      description: 'Provide professional home cleaning and housekeeping.',
      requiresServiceSpecificDocs: false,
      requiredDocTypes: [],
      trainingModules: ['Module 1: Household Safety', 'Module 2: Hygiene Standards'],
    ),
    ServiceDefinition(
      id: 'dog_walker',
      name: 'Dog Walker',
      description: 'Provide safe pet walking and care services.',
      requiresServiceSpecificDocs: false,
      requiredDocTypes: [],
      trainingModules: ['Module 1: Animal Handling Safety', 'Module 2: Emergency Response'],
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

  List<UserServiceEnrollment> getUserEnrollments(String mobileNumber) {
    // If user has no enrollments yet, seed them with test data for demonstration!
    if (!_userEnrollments.containsKey(mobileNumber) || _userEnrollments[mobileNumber]!.isEmpty) {
      _userEnrollments[mobileNumber] = [
        UserServiceEnrollment(
          serviceId: 'pandit',
          status: ServiceState.waitingForApproval,
        ),
        UserServiceEnrollment(
          serviceId: 'maid',
          status: ServiceState.pendingTraining, // Represents the "Approved / Pending Training" state
        ),
      ];
    }
    return _userEnrollments[mobileNumber]!;
  }

  void optInService(String mobileNumber, String serviceId) {
    final enrollments = getUserEnrollments(mobileNumber);
    final existing = enrollments.where((e) => e.serviceId == serviceId);
    if (existing.isEmpty) {
      enrollments.add(UserServiceEnrollment(
        serviceId: serviceId,
        status: ServiceState.draft,
      ));
    }
  }

  void removeServiceDraft(String mobileNumber, String serviceId) {
    final enrollments = getUserEnrollments(mobileNumber);
    enrollments.removeWhere((e) => e.serviceId == serviceId && e.status == ServiceState.draft);
  }

  void submitApplication(String mobileNumber, String serviceId) {
    final enrollments = getUserEnrollments(mobileNumber);
    final enrollment = enrollments.firstWhere((e) => e.serviceId == serviceId);
    if (enrollment.status == ServiceState.draft) {
      enrollment.status = ServiceState.waitingForApproval;
    }
  }

  void pullBackToDraft(String mobileNumber, String serviceId) {
    final enrollments = getUserEnrollments(mobileNumber);
    final enrollment = enrollments.firstWhere((e) => e.serviceId == serviceId);
    if (enrollment.status == ServiceState.waitingForApproval) {
      enrollment.status = ServiceState.draft;
    }
  }

  void completeTraining(String mobileNumber, String serviceId) {
    final enrollments = getUserEnrollments(mobileNumber);
    final enrollment = enrollments.firstWhere((e) => e.serviceId == serviceId);
    if (enrollment.status == ServiceState.pendingTraining) {
      enrollment.status = ServiceState.active;
    }
  }

  // Fetch gigs relevant to the user's active services
  List<Map<String, dynamic>> getIncomingGigs(String mobileNumber) {
    final userEnrollments = getUserEnrollments(mobileNumber);
    final activeServiceIds = userEnrollments
        .where((e) => e.status == ServiceState.active)
        .map((e) => e.serviceId)
        .toSet();

    return _mockGigs.where((g) => activeServiceIds.contains(g['serviceId'])).toList();
  }
}