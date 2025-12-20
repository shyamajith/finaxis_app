import 'package:flutter/material.dart';
import '../../theme.dart';
import 'profile_info_screen.dart';


class OtpScreen extends StatefulWidget {
  final String mobile;
  final bool isSignUp;

  const OtpScreen({
    Key? key,
    required this.mobile,
    required this.isSignUp,
  }) : super(key: key);

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final TextEditingController _otpController = TextEditingController();
  bool _isValid = true;

 void _verifyOtp() {
  if (_otpController.text.length != 6) {
    setState(() => _isValid = false);
    return;
  }

  if (widget.isSignUp) {
    // New user → complete profile
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const ProfileInfoScreen(),
      ),
    );
  } else {
    // Existing user → go home
    Navigator.pushReplacementNamed(context, '/home');
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBlack,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 30),

            const Text(
              'Enter OTP',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'OTP sent to +91 ${widget.mobile}',
              style: const TextStyle(color: Colors.white54),
            ),

            const SizedBox(height: 30),

            TextField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                counterText: '',
                hintText: '6-digit OTP',
                hintStyle: const TextStyle(color: Colors.white38),
                errorText: _isValid ? null : 'Enter valid OTP',
                filled: true,
                fillColor: Colors.grey.shade900,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (_) {
                if (!_isValid) setState(() => _isValid = true);
              },
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _verifyOtp,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kGold,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Verify OTP'),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
