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
  final String name;
  final String description;
  final bool requiresServiceSpecificDocs;
  final List<String> requiredDocTypes;
  final List<String> trainingModules;

  ServiceDefinition({
    required this.id,
    required this.name,
    required this.description,
    required this.requiresServiceSpecificDocs,
    required this.requiredDocTypes,
    required this.trainingModules,
  });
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
}