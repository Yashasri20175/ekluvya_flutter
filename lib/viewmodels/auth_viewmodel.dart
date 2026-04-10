import '../services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthViewModel {
  final ApiService api = ApiService();

  String? _extractAccessToken(dynamic res) {
    if (res is! Map<String, dynamic>) {
      return null;
    }

    return res['response']?['access_token'] ??
        res['token'] ??
        res['data']?['token'];
  }

  Future<Map<String, dynamic>> sendOtp(String phone) async {
    try {
      if (phone.length < 10) {
        return {"success": false, "message": "Enter valid number"};
      }

      final identifyRes = await api.identifyUser(phone);

      if (identifyRes?['status'] != "success") {
        return {"success": false, "message": "Something went wrong"};
      }

      final exists = identifyRes?['response']?['exists'] ?? false;

      final res = await api.sendOtp(phone);

      if (res?['status'] == "success") {
        return {"success": true, "exists": exists};
      } else {
        return {"success": false, "message": "Failed to send OTP"};
      }
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }

  Future<Map<String, dynamic>> verifyOtp(String phone, String otp) async {
    try {
      if (otp.length < 6) {
        return {"success": false, "message": "Enter full OTP"};
      }

      final res = await api.validateOtp(phone, otp);

      if (res?['status'] == "success") {
        final token = _extractAccessToken(res);

        if (token != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('token', token);
        }

        return {"success": true};
      } else {
        return {"success": false, "message": "Invalid OTP"};
      }
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }

  Future<bool> resendOtp(String phone) async {
    try {
      final res = await api.sendOtp(phone);
      return res?['status'] == "success";
    } catch (e) {
      return false;
    }
  }
}
