import 'package:flutter/material.dart';
import '../../models/service_model.dart';
import '../../services/service_locator.dart';
import '../documents/document_upload_page.dart';
import '../services/service_selection_page.dart';
import '../training/training_page.dart';

class UserDashboardPage extends StatefulWidget {
  final String mobileNumber;

  const UserDashboardPage({super.key, required this.mobileNumber});

  @override
  State<UserDashboardPage> createState() => _UserDashboardPageState();
}

class _UserDashboardPageState extends State<UserDashboardPage> {
  final _serviceManager = ServiceLocator.serviceManager;

  @override
  Widget build(BuildContext context) {
    final userEnrollments = _serviceManager.getUserEnrollments(widget.mobileNumber);
    final availableServices = _serviceManager.availableServices;

    // Helper to find service definition by ID
    ServiceDefinition? getServiceDef(String serviceId) {
      try {
        return availableServices.firstWhere((s) => s.id == serviceId);
      } catch (_) {
        return null;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Service Dashboard'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'Opt-in for New Services',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ServiceSelectionPage(mobileNumber: widget.mobileNumber),
                ),
              ).then((_) => setState(() {}));
            },
          ),
        ],
      ),
      body: userEnrollments.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.work_outline, size: 64, color: Colors.grey),
                    const SizedBox(height: 16),
                    const Text(
                      'No Services Opted-In Yet',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Get started by choosing services like Pandit, Maid, or RTO Agent to start earning.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black54),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ServiceSelectionPage(mobileNumber: widget.mobileNumber),
                          ),
                        ).then((_) => setState(() {}));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Browse Available Services'),
                    ),
                  ],
                ),
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Your Enrolled Services',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Track your independent application lifecycles below.',
                    style: TextStyle(fontSize: 14, color: Colors.black54),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ListView.builder(
                      itemCount: userEnrollments.length,
                      itemBuilder: (context, index) {
                        final enrollment = userEnrollments[index];
                        final serviceDef = getServiceDef(enrollment.serviceId);

                        if (serviceDef == null) return const SizedBox.shrink();

                        return Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: _getStatusColor(enrollment.status), width: 1.5),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      serviceDef.name,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Chip(
                                      label: Text(
                                        _getStatusLabel(enrollment.status),
                                        style: const TextStyle(fontSize: 12, color: Colors.white),
                                      ),
                                      backgroundColor: _getStatusColor(enrollment.status),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  serviceDef.description,
                                  style: const TextStyle(color: Colors.black54, fontSize: 13),
                                ),
                                const SizedBox(height: 12),
                                const Divider(),
                                const SizedBox(height: 8),
                                _buildStateActionRow(enrollment, serviceDef),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildStateActionRow(UserServiceEnrollment enrollment, ServiceDefinition serviceDef) {
    switch (enrollment.status) {
      case ServiceState.draft:
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Action required: Upload documents', style: TextStyle(fontSize: 13, color: Colors.orange)),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DocumentUploadPage(
                      mobileNumber: widget.mobileNumber,
                      serviceId: serviceDef.id,
                    ),
                  ),
                ).then((_) => setState(() {}));
              },
              icon: const Icon(Icons.upload_file, size: 16),
              label: const Text('Complete Setup'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
            ),
          ],
        );

      case ServiceState.waitingForApproval:
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Submitted to admin queue', style: TextStyle(fontSize: 13, color: Colors.amber)),
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _serviceManager.pullBackToDraft(widget.mobileNumber, serviceDef.id);
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Application pulled back to Draft for editing.')),
                );
              },
              icon: const Icon(Icons.undo, size: 16, color: Colors.red),
              label: const Text('Pull Back to Edit', style: TextStyle(color: Colors.red)),
            ),
          ],
        );

      case ServiceState.underEvaluation:
        return const Text(
          '🔒 Under review by Admin. Edits are locked.',
          style: TextStyle(fontSize: 13, fontStyle: FontStyle.italic, color: Colors.purple),
        );

      case ServiceState.pendingTraining:
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Documents approved! Training pending.', style: TextStyle(fontSize: 13, color: Colors.indigo)),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TrainingPage(
                      mobileNumber: widget.mobileNumber,
                      serviceId: serviceDef.id,
                    ),
                  ),
                ).then((_) => setState(() {})); // Refresh dashboard upon return
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
              child: const Text('Start Training'),
            ),
          ],
        );

      case ServiceState.active:
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('🟢 Ready to receive service requests', style: TextStyle(fontSize: 13, color: Colors.green, fontWeight: FontWeight.bold)),
            TextButton(
              onPressed: () {
                // TODO: View active service client orders
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Viewing active service gig panel...')),
                );
              },
              child: const Text('View Gigs'),
            ),
          ],
        );

      case ServiceState.optedOut:
        return const Text('Service opted out.', style: TextStyle(fontSize: 13, color: Colors.grey));
    }
  }

  String _getStatusLabel(ServiceState state) {
    switch (state) {
      case ServiceState.draft:
        return 'Draft';
      case ServiceState.waitingForApproval:
        return 'Waiting Approval';
      case ServiceState.underEvaluation:
        return 'Under Evaluation';
      case ServiceState.pendingTraining:
        return 'Pending Training';
      case ServiceState.active:
        return 'Active';
      case ServiceState.optedOut:
        return 'Opted Out';
    }
  }

  Color _getStatusColor(ServiceState state) {
    switch (state) {
      case ServiceState.draft:
        return Colors.orange;
      case ServiceState.waitingForApproval:
        return Colors.amber.shade800;
      case ServiceState.underEvaluation:
        return Colors.purple;
      case ServiceState.pendingTraining:
        return Colors.indigo;
      case ServiceState.active:
        return Colors.green;
      case ServiceState.optedOut:
        return Colors.grey;
    }
  }
}