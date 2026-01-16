class AppConfig {
  // Gunakan IP ini jika pakai Android Emulator: 10.0.2.2
  // Gunakan localhost jika pakai iOS Simulator
  static const String baseUrl = "http://localhost:8080";
  static const String apiBaseUrl = "$baseUrl/api";
  static const String authBaseUrl = "$baseUrl/auth";
}
