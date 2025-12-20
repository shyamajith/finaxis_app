// lib/screens/auth/kyc_upload_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../theme.dart';
import 'kyc_success_screen.dart';

class KycUploadScreen extends StatefulWidget {
  const KycUploadScreen({Key? key}) : super(key: key);

  @override
  State<KycUploadScreen> createState() => _KycUploadScreenState();
}

class _KycUploadScreenState extends State<KycUploadScreen> {
  File? _panFile;
  File? _idFile;

  bool get _canContinue => _panFile != null && _idFile != null;

  Future<void> _pickFile(bool isPan) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        if (isPan) {
          _panFile = File(result.files.single.path!);
        } else {
          _idFile = File(result.files.single.path!);
        }
      });
    }
  }

  void _submitKyc() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const KycSuccessScreen(),
      ),
    );
  }

  Widget _uploadTile({
    required String title,
    required File? file,
    required VoidCallback onTap,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade900,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade800),
      ),
      child: Row(
        children: [
          const Icon(Icons.upload_file, color: kGold),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              file == null
                  ? title
                  : file.path.split('/').last,
              style: TextStyle(
                color: file == null ? Colors.white54 : Colors.white,
              ),
            ),
          ),
          TextButton(
            onPressed: onTap,
            child: Text(file == null ? 'Upload' : 'Change'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBlack,
      appBar: AppBar(
        title: const Text('KYC Verification'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),

            const Text(
              'Upload Documents',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
            ),

            const SizedBox(height: 8),

            const Text(
              'Required to activate your account',
              style: TextStyle(color: Colors.white54),
            ),

            const SizedBox(height: 30),

            _uploadTile(
              title: 'Upload PAN Card',
              file: _panFile,
              onTap: () => _pickFile(true),
            ),

            const SizedBox(height: 16),

            _uploadTile(
              title: 'Upload Aadhaar / Passport',
              file: _idFile,
              onTap: () => _pickFile(false),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _canContinue ? _submitKyc : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kGold,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Submit KYC'),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
