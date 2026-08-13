import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://193.203.184.36:5000/api/auth';
  static const String fallbackUrl = 'http://localhost:5000/api/auth';

  static Future<Map<String, dynamic>> loginPassword({
    required String cnic,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'cnic': cnic, 'password': password}),
      );
      return jsonDecode(response.body);
    } catch (e) {
      final response = await http.post(
        Uri.parse('$fallbackUrl/login-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'cnic': cnic, 'password': password}),
      );
      return jsonDecode(response.body);
    }
  }

  static Future<Map<String, dynamic>> sendOtp({
    required String cnic,
    required String phoneNumber,
    String? fullName,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/send-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'cnic': cnic,
          'phone_number': phoneNumber,
          'full_name': fullName ?? "King's Customer",
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      final response = await http.post(
        Uri.parse('$fallbackUrl/send-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'cnic': cnic,
          'phone_number': phoneNumber,
          'full_name': fullName ?? "King's Customer",
        }),
      );
      return jsonDecode(response.body);
    }
  }

  static Future<Map<String, dynamic>> resetPasswordOtp({
    required String cnic,
    required String otpCode,
    required String newPassword,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/reset-password-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'cnic': cnic, 'otp_code': otpCode, 'new_password': newPassword}),
      );
      return jsonDecode(response.body);
    } catch (e) {
      final response = await http.post(
        Uri.parse('$fallbackUrl/reset-password-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'cnic': cnic, 'otp_code': otpCode, 'new_password': newPassword}),
      );
      return jsonDecode(response.body);
    }
  }
}
