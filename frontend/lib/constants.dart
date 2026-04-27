class ApiConstants {
  // Change this to your backend IP/host
  // For Android emulator use 10.0.2.2, for physical device use your PC's IP
  static const String baseUrl = 'http://localhost:8080';

  static const String dashboard = '$baseUrl/dashboard';
  static const String wallet = '$baseUrl/wallet';
  static const String expenses = '$baseUrl/expenses';
  static const String notes = '$baseUrl/notes';
}
