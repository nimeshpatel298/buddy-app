import 'package:flutter/material.dart';

import '../../models/service_model.dart';
import '../../services/service_locator.dart';
import '../dashboard/main_dashboard_page.dart';
import '../dashboard/user_dashboard_page.dart';

class OtpPage extends StatefulWidget {
  final String mobileNumber;

  const OtpPage({super.key, required this.mobileNumber});

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  final _otpController = TextEditingController();
  final bool _isLoading = false;

  Future<void> _handleVerifyOtp(String enteredCode) async {
    final authService = ServiceLocator.authService;

    final success = await authService.verifyOtp(
      mobileNumber: widget.mobileNumber,
      otp: enteredCode,
    );

    if (success && mounted) {
      // Fetch user enrollments and check active service state machine
      final serviceManager = ServiceLocator.serviceManager;
      final enrollments = serviceManager.getUserEnrollments(
        widget.mobileNumber,
      );
      final hasActiveService = enrollments.any(
        (e) => e.status == ServiceState.active,
      );

      final Widget landingPage = hasActiveService
          ? MainDashboardPage(mobileNumber: widget.mobileNumber)
          : UserDashboardPage(mobileNumber: widget.mobileNumber);

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => landingPage),
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid or expired OTP. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verify OTP')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.lock_outline_rounded,
              size: 64,
              color: Colors.blue,
            ),
            const SizedBox(height: 24),
            const Text(
              'Enter Verification Code',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'We have sent a 4-digit OTP to ${widget.mobileNumber.startsWith('+') ? widget.mobileNumber : '+91 ${widget.mobileNumber}'}\n(Mock OTP is 1234)',
              style: const TextStyle(fontSize: 14, color: Colors.black54),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            TextField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              maxLength: 4,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                letterSpacing: 8,
                fontWeight: FontWeight.bold,
              ),
              decoration: InputDecoration(
                counterText: '',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                hintText: '----',
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading
                  ? null
                  : () => _handleVerifyOtp(_otpController.text.trim()),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Verify OTP', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
