enum ServiceState {
  draft,
  waitingForApproval,
  underEvaluation,
  pendingTraining,
  active,
  optedOut,
}

class ServiceDefinition {
  final String id;
  final String slug;
  final String name;
  final String description;
  final bool isEnabled;
  final bool requiresServiceSpecificDocs;
  final List<String> requiredDocTypes;
  final List<String> trainingModules;

  ServiceDefinition({
    required this.id,
    String? slug,
    required this.name,
    required this.description,
    this.isEnabled = true,
    required this.requiresServiceSpecificDocs,
    required this.requiredDocTypes,
    required this.trainingModules,
  }) : slug = slug ?? id;

  factory ServiceDefinition.fromMap(Map<String, dynamic> map) {
    final rowId = map['id'].toString();
    return ServiceDefinition(
      id: rowId,
      slug: (map['slug'] ?? rowId).toString(),
      name: map['name'] as String,
      description: (map['description'] as String?) ?? '',
      isEnabled: (map['is_enabled'] as bool?) ?? true,
      requiresServiceSpecificDocs:
          (map['requires_service_specific_docs'] as bool?) ?? false,
      requiredDocTypes: List<String>.from(map['required_doc_types'] ?? const []),
      trainingModules: List<String>.from(map['training_modules'] ?? const []),
    );
  }
}

class UserServiceEnrollment {
  final String serviceId;
  ServiceState status;
  List<String> uploadedServiceDocs;
  List<String> completedTrainings;

  UserServiceEnrollment({
    required this.serviceId,
    this.status = ServiceState.draft,
    List<String>? uploadedServiceDocs,
    List<String>? completedTrainings,
  })  : uploadedServiceDocs = uploadedServiceDocs ?? [],
        completedTrainings = completedTrainings ?? [];

  factory UserServiceEnrollment.fromMap(Map<String, dynamic> map) {
    return UserServiceEnrollment(
      serviceId: map['service_id'].toString(),
      status: parseStatus((map['status'] as String?) ?? 'draft'),
      uploadedServiceDocs:
          List<String>.from(map['uploaded_service_docs'] ?? const []),
      completedTrainings:
          List<String>.from(map['completed_trainings'] ?? const []),
    );
  }

  static ServiceState parseStatus(String raw) {
    switch (raw) {
      case 'waiting_for_approval':
        return ServiceState.waitingForApproval;
      case 'under_evaluation':
        return ServiceState.underEvaluation;
      case 'pending_training':
        return ServiceState.pendingTraining;
      case 'active':
        return ServiceState.active;
      case 'opted_out':
        return ServiceState.optedOut;
      case 'draft':
      default:
        return ServiceState.draft;
    }
  }

  String get dbStatus => statusToDb(status);

  static String statusToDb(ServiceState state) {
    switch (state) {
      case ServiceState.draft:
        return 'draft';
      case ServiceState.waitingForApproval:
        return 'waiting_for_approval';
      case ServiceState.underEvaluation:
        return 'under_evaluation';
      case ServiceState.pendingTraining:
        return 'pending_training';
      case ServiceState.active:
        return 'active';
      case ServiceState.optedOut:
        return 'opted_out';
    }
  }
}