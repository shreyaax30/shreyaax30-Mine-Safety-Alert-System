import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AuthProvider extends ChangeNotifier{
  //Password visibility state
  bool _isPasswordVisible = false;

  bool get isPasswordVisible => _isPasswordVisible;

  void togglePasswordVisibility(bool isPasswordVisible){
    _isPasswordVisible = !_isPasswordVisible;
    notifyListeners();
  }

  // Store form fields
  String _fullName = '';
  String _employeeId = '';
  String password = '';
  String confirmPassword = '';

  String get fullName => _fullName;
  String get employeeId => _employeeId;
  
  //for login
    String? _token; // JWT Token

    // Add this getter:
  String? get token => _token;




  // For showing loading indicator
  bool isLoading = false;

  void setToken(String newToken) {
    _token = newToken;
    notifyListeners();
  }

  // Setters for form fields
  void setFullName(String value) {
    _fullName = value;
    notifyListeners();
  }

  void setEmployeeId(String value) {
    _employeeId = value;
    notifyListeners();
  }

  void setPassword(String value) {
    password = value;
    notifyListeners();
  }

  void setConfirmPassword(String value) {
    confirmPassword = value;
    notifyListeners();
  }
  
  //Function for login()
Future<Map<String, dynamic>?> login(String employeeId, String password, BuildContext context) async {
  final url = Uri.parse('http://10.0.2.2:8000/api/login/');


  try {
    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "username": employeeId,
        "password": password,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      _token = data['access']; // Save token if needed
      _employeeId = employeeId;
      notifyListeners();

      return {
        'token': _token,
        'employeeId': employeeId, // 👈 return this for other providers
      };
    }
     else {
      print(' Employee login failed with status code: ${response.statusCode}');
      print(' Backend response: ${response.body}');
      return null; 
    }
  } catch (e) {
    print('Login error: $e');
    return null; 
  }
}

  // Logout Function
  void logout(BuildContext context) {
    _token = null;
    _fullName = '';
    _employeeId = '';
    notifyListeners();

    Navigator.pushReplacementNamed(context, '/login');
  }

  // Function to call Django API for signup

  Future<void> signup(BuildContext context) async{
    if(password != confirmPassword){
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Passwords do not match')),
      );
      return;
    }

    isLoading = true;
    notifyListeners();

    final url = Uri.parse('http://10.0.2.2:8000/api/auth/register/'); // Update with your Django API endpoint
    
    try{
      final response = await http.post(
        url,
        headers: {
         'Content-Type': 'application/json',
         },
        body: jsonEncode({
          "fullName": fullName,
          "employee_id": employeeId,
          "password": password,
        }),
      );
      print('Status code: ${response.statusCode}');
     print('Response body: ${response.body}');
      isLoading = false;
      notifyListeners();
      
      if (response.statusCode == 201) {
        // Success
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Registration successful')),
        );
        Navigator.pop(context); // Go back to login page
      } else {
        // Failure
        final data = json.decode(response.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['error'] ?? 'Signup failed')),
        );
      }
    } catch (e) {
      isLoading = false;
      notifyListeners();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred')),
      );
    }

  }
}

