import 'package:flutter/material.dart';
import '../../theme.dart';
import 'otp_screen.dart';




class MobileNumberScreen extends StatefulWidget {
  final bool isSignUp;

  const MobileNumberScreen({Key? key, required this.isSignUp}) : super(key: key);

  @override
  State<MobileNumberScreen> createState() => _MobileNumberScreenState();
}

class _MobileNumberScreenState extends State<MobileNumberScreen> {
  final TextEditingController _phoneController = TextEditingController();
  bool _isValid = true;

void _continue() {
  final phone = _phoneController.text.trim();

  if (phone.length != 10) {
    setState(() => _isValid = false);
    return;
  }

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => OtpScreen(
        mobile: phone,
        isSignUp: widget.isSignUp,
      ),
    ),
  );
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
              'Enter mobile number',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'We will send you an OTP for verification',
              style: TextStyle(color: Colors.white54),
            ),

            const SizedBox(height: 30),

            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                counterText: '',
                prefixText: '+91 ',
                prefixStyle: const TextStyle(color: Colors.white),
                hintText: 'Mobile number',
                hintStyle: const TextStyle(color: Colors.white38),
                errorText: _isValid ? null : 'Enter a valid 10-digit number',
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
                onPressed: _continue,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kGold,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Continue'),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
