import 'package:flutter/material.dart';
import '../../models/service_model.dart';
import '../../services/service_locator.dart';
import '../dashboard/user_dashboard_page.dart';

class ServiceSelectionPage extends StatefulWidget {
  final String mobileNumber;

  const ServiceSelectionPage({super.key, required this.mobileNumber});

  @override
  State<ServiceSelectionPage> createState() => _ServiceSelectionPageState();
}

class _ServiceSelectionPageState extends State<ServiceSelectionPage> {
  final _serviceManager = ServiceLocator.serviceManager;

  List<ServiceDefinition> _services = [];
  List<UserServiceEnrollment> _enrollments = [];
  bool _isLoading = true;
  bool _isMutating = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final services = await _serviceManager.fetchEnabledServices();
      final enrollments = await _serviceManager.fetchUserEnrollments(widget.mobileNumber);

      if (!mounted) return;
      setState(() {
        _services = services;
        _enrollments = enrollments;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to load services: $e';
        _isLoading = false;
      });
    }
  }

  UserServiceEnrollment? _findEnrollment(String serviceId) {
    try {
      return _enrollments.firstWhere((e) => e.serviceId == serviceId);
    } catch (_) {
      return null;
    }
  }

  Future<void> _toggleService(
    ServiceDefinition service,
    UserServiceEnrollment? existing,
    bool? isSelected,
  ) async {
    if (_isMutating || isSelected == null) return;

    if (!isSelected &&
        existing != null &&
        existing.status != ServiceState.draft) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'This service is already submitted or active and cannot be unchecked here.',
          ),
        ),
      );
      return;
    }

    setState(() => _isMutating = true);

    try {
      if (isSelected) {
        await _serviceManager.optInServiceAsync(widget.mobileNumber, service.id);
      } else {
        await _serviceManager.removeServiceDraftAsync(widget.mobileNumber,
          service.id,
        );
      }

      final updated =
          await _serviceManager.fetchUserEnrollments(widget.mobileNumber);
      if (!mounted) return;
      setState(() {
        _enrollments = updated;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update selection: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isMutating = false);
      }
    }
  }

  void _proceedToDashboard() {
    if (_enrollments.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one service to continue.'),
        ),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) =>
            UserDashboardPage(mobileNumber: widget.mobileNumber),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Services'),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_errorMessage!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadData,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return Column(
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
            itemCount: _services.length,
            itemBuilder: (context, index) {
              final service = _services[index];
              final enrollment = _findEnrollment(service.id);
              final optedIn = enrollment != null;

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
                child: CheckboxListTile(
                  title: Text(
                    service.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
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
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.white,
                            ),
                          ),
                          backgroundColor: Colors.blueGrey,
                          padding: EdgeInsets.zero,
                        ),
                      ],
                    ],
                  ),
                  value: optedIn,
                  onChanged: _isMutating
                      ? null
                      : (bool? value) =>
                          _toggleService(service, enrollment, value),
                  secondary: const Icon(
                    Icons.room_service_rounded,
                    color: Colors.blue,
                  ),
                  activeColor: Colors.blue,
                  checkboxShape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: _isMutating ? null : _proceedToDashboard,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text(
            'Continue to Document Upload',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}