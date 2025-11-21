import 'dart:convert';
import 'package:http/http.dart' as http;


class ApiService{
  static const String baseUrl = "http://10.0.2.2:8000/api/auth/";
  
  /* This function will be called when the user taps “Sign Up” in Flutter */
  Future<bool> registerEmployee(String username, String password) async{
    final url = Uri.parse("${baseUrl}register/");

    final response = await http.post(
     url,
     body: jsonEncode({
        "username": username,
        "password": password,
        "is_employee": true, // tells Django this is an employee
      }),
    );
   if (response.statusCode == 201) {
      print("✅ Registration successful");
      return true;
    } else {
      print("❌ Registration failed: ${response.body}");
      return false;
    }
  }
}