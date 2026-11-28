import 'package:flutter/material.dart';
import '../../services/service_locator.dart';
import '../dashboard/user_dashboard_page.dart';
import '../../models/service_model.dart';
// We will create this onboarding dashboard next!
// import 'onboarding_dashboard_page.dart'; 

class ServiceSelectionPage extends StatefulWidget {
  final String mobileNumber;

  const ServiceSelectionPage({super.key, required this.mobileNumber});

  @override
  State<ServiceSelectionPage> createState() => _ServiceSelectionPageState();
}

class _ServiceSelectionPageState extends State<ServiceSelectionPage> {
  final _serviceManager = ServiceLocator.serviceManager;
  late List<UserServiceEnrollment> _enrollments;

  @override
  void initState() {
    super.initState();
    _enrollments = _serviceManager.getUserEnrollments(widget.mobileNumber);
  }

  bool _isOptedIn(String serviceId) {
    return _enrollments.any((e) => e.serviceId == serviceId);
  }

  void _toggleService(ServiceDefinition service, bool? isSelected) {
    setState(() {
      if (isSelected == true) {
        _serviceManager.optInService(widget.mobileNumber, service.id);
      } else {
        // Can only remove if it's currently in Draft state
        try {
          _serviceManager.removeServiceDraft(widget.mobileNumber, service.id);
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Cannot remove service once submitted for approval.')),
          );
        }
      }
      _enrollments = _serviceManager.getUserEnrollments(widget.mobileNumber);
    });
  }

  void _proceedToDashboard() {
    if (_enrollments.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one service to continue.')),
      );
      return;
    }

    // Navigate to the User Dashboard / Status Page
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => UserDashboardPage(mobileNumber: widget.mobileNumber),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final availableServices = _serviceManager.availableServices;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Services'),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Choose the services you want to offer',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'You can opt-in for one or multiple services. Each service will require document verification and training.',
              style: TextStyle(fontSize: 14, color: Colors.black54),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: availableServices.length,
                itemBuilder: (context, index) {
                  final service = availableServices[index];
                  final optedIn = _isOptedIn(service.id);
                  
                  // Find current state if already opted in
                  UserServiceEnrollment? enrollment;
                  try {
                    enrollment = _enrollments.firstWhere((e) => e.serviceId == service.id);
                  } catch (_) {}

                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 2,
                    child: CheckboxListTile(
                      title: Text(
                        service.name,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(service.description),
                          if (enrollment != null) ...[
                            const SizedBox(height: 6),
                            Chip(
                              label: Text(
                                'Status: ${enrollment.status.name.toUpperCase()}',
                                style: const TextStyle(fontSize: 10, color: Colors.white),
                              ),
                              backgroundColor: Colors.blueGrey,
                              padding: EdgeInsets.zero,
                            ),
                          ],
                        ],
                      ),
                      value: optedIn,
                      onChanged: (bool? value) {
                        // Prevent unchecking if already submitted/approved
                        if (enrollment != null && enrollment.status != ServiceState.draft) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('This service is already submitted or active and cannot be unchecked here.')),
                          );
                          return;
                        }
                        _toggleService(service, value);
                      },
                      secondary: const Icon(Icons.room_service_rounded, color: Colors.blue),
                      activeColor: Colors.blue,
                      checkboxShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _proceedToDashboard,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Continue to Document Upload', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}