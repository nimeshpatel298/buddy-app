import 'package:flutter/material.dart';
import '../../models/service_model.dart';
import '../../services/service_locator.dart';

class DocumentUploadPage extends StatefulWidget {
  final String mobileNumber;
  final String serviceId;

  const DocumentUploadPage({
    super.key,
    required this.mobileNumber,
    required this.serviceId,
  });

  @override
  State<DocumentUploadPage> createState() => _DocumentUploadPageState();
}

class _DocumentUploadPageState extends State<DocumentUploadPage> {
  final _serviceManager = ServiceLocator.serviceManager;
  
  // Mock tracking of uploaded file names
  final Map<String, String> _uploadedFiles = {};
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    // Find service definition
    ServiceDefinition? serviceDef;
    try {
      serviceDef = _serviceManager.availableServices.firstWhere(
        (s) => s.id == widget.serviceId,
      );
    } catch (_) {
      serviceDef = null;
    }

    if (serviceDef == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('Service not found.')),
      );
    }

    final userEnrollments = _serviceManager.getUserEnrollments(widget.mobileNumber);
    UserServiceEnrollment? enrollment;
    try {
      enrollment = userEnrollments.firstWhere((e) => e.serviceId == widget.serviceId);
    } catch (_) {
      enrollment = null;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Documents: ${serviceDef.name}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Required Verification Documents',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Please upload the required platform common documents and service-specific documents to proceed.',
              style: TextStyle(fontSize: 14, color: Colors.black54),
            ),
            const SizedBox(height: 24),

            // Section 1: Common Documents (Platform-wide)
            const Text(
              '1. Common Platform Documents ',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue),
            ),
            const SizedBox(height: 8),
            _buildDocUploadCard('Aadhaar / ID Proof (Front & Back) Test', 'aadhaar_id'),
            _buildDocUploadCard('Passport Size Photo / Selfie', 'profile_selfie'),

            const SizedBox(height: 24),

            // Section 2: Service-Specific Documents (Dynamic)
            const Text(
              '2. Service-Specific Documents',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue),
            ),
            const SizedBox(height: 8),
            if (!serviceDef.requiresServiceSpecificDocs)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.shade300),
                ),
                child: Text(
                  'No extra service-specific documents required for this category. You only need the common platform documents!',
                  style: TextStyle(color: Colors.green.shade800),
                ),
              )
            else
              ...serviceDef.requiredDocTypes.map((docType) {
                return _buildDocUploadCard(docType, 'specific_$docType');
              }),

            const SizedBox(height: 40),

            // Submit Button
            ElevatedButton(
              onPressed: _isSubmitting ? null : () => _handleSubmitApplication(enrollment),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _isSubmitting
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      'Submit Application for Approval',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocUploadCard(String title, String docKey) {
    final bool isUploaded = _uploadedFiles.containsKey(docKey);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isUploaded ? 'File: ${_uploadedFiles[docKey]}' : 'Not uploaded yet',
                    style: TextStyle(
                      fontSize: 13,
                      color: isUploaded ? Colors.green : Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton.icon(
              onPressed: () {
                // Simulate file picker selection
                setState(() {
                  _uploadedFiles[docKey] = 'document_${DateTime.now().millisecondsSinceEpoch}.pdf';
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Uploaded $title successfully!')),
                );
              },
              icon: Icon(isUploaded ? Icons.check_circle : Icons.upload_file, size: 18),
              label: Text(isUploaded ? 'Change' : 'Upload'),
              style: ElevatedButton.styleFrom(
                backgroundColor: isUploaded ? Colors.green.shade50 : Colors.grey.shade100,
                foregroundColor: isUploaded ? Colors.green.shade800 : Colors.black87,
                elevation: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleSubmitApplication(UserServiceEnrollment? enrollment) {
    if (enrollment == null) return;

    // Check if minimum common documents are attached
    if (!_uploadedFiles.containsKey('aadhaar_id') || !_uploadedFiles.containsKey('profile_selfie')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upload all required common platform documents.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    // Simulate network delay
    Future.delayed(const Duration(seconds: 1), () {
      _serviceManager.submitApplication(widget.mobileNumber, widget.serviceId);
      
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Application submitted successfully! Status: Waiting for Approval.')),
        );
        Navigator.pop(context); // Return to service selection page
      }
    });
  }
}