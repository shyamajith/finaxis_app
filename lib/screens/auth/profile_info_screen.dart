import 'package:flutter/material.dart';
import '../../theme.dart';
import 'kyc_upload_screen.dart';


class ProfileInfoScreen extends StatefulWidget {
  const ProfileInfoScreen({Key? key}) : super(key: key);

  @override
  State<ProfileInfoScreen> createState() => _ProfileInfoScreenState();
}

class _ProfileInfoScreenState extends State<ProfileInfoScreen> {
  final _nameController = TextEditingController();
  DateTime? _dob;

  bool _isValid = true;

  Future<void> _pickDob() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark(),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _dob = picked);
    }
  }

  void _continue() {
    if (_nameController.text.trim().isEmpty || _dob == null) {
      setState(() => _isValid = false);
      return;
    }

    // MOCK SAVE (later -> backend)
   Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => const KycUploadScreen(),
  ),
);

  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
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
            const SizedBox(height: 20),

            const Text(
              'Basic Profile Info',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Enter details exactly as per PAN card',
              style: TextStyle(color: Colors.white54),
            ),

            const SizedBox(height: 30),

            // FULL NAME
            TextField(
              controller: _nameController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Full Name',
                hintText: 'As per PAN',
                errorText: !_isValid && _nameController.text.isEmpty
                    ? 'Required'
                    : null,
              ),
            ),

            const SizedBox(height: 20),

            // DOB
            GestureDetector(
              onTap: _pickDob,
              child: AbsorbPointer(
                child: TextField(
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Date of Birth',
                    hintText: _dob == null
                        ? 'Select DOB'
                        : '${_dob!.day}/${_dob!.month}/${_dob!.year}',
                    errorText: !_isValid && _dob == null ? 'Required' : null,
                    suffixIcon: const Icon(Icons.calendar_today),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // COUNTRY (LOCKED)
            TextField(
              enabled: false,
              decoration: const InputDecoration(
                labelText: 'Country',
                hintText: 'India',
              ),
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
