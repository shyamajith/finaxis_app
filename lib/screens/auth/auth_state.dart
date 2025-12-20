enum AuthStatus {
  unauthenticated,   // fresh app / logged out
  otpSent,           // mobile entered
  otpVerified,       // OTP success
  profileIncomplete, // name, DOB pending
  authenticated,     // can access home
}
