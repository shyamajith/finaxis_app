import 'package:flutter/foundation.dart';
import 'auth_state.dart';

class AuthController extends ChangeNotifier {
  AuthStatus _status = AuthStatus.unauthenticated;

  AuthStatus get status => _status;

  void sendOtp() {
    _status = AuthStatus.otpSent;
    notifyListeners();
  }

  void verifyOtp() {
    _status = AuthStatus.otpVerified;
    notifyListeners();
  }

  void completeProfile() {
    _status = AuthStatus.authenticated;
    notifyListeners();
  }

  void logout() {
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}
