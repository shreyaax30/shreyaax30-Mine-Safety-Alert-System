import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mine_safety_app/screens/admin/admin_dashboard.dart';
import 'dart:convert';
import 'package:mine_safety_app/services/admin_api_service.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;

  void loginAdmin() async {
  final username = _usernameController.text.trim();
  final password = _passwordController.text.trim();

  if (username.isEmpty || password.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Please enter both ID and password')),
    );
    return;
  }

  setState(() {
    _isLoading = true;
  });

  try {
    final response = await AdminApiService.loginAdmin(username, password);

    if (response['status'] == 'success') {
      final token = response['token'] as String?;
      final adminId = response['admin_id'] as String? ?? username;
      final adminName = response['admin_name'] as String? ?? 'Admin';
      // TODO: Save token (e.g., SharedPreferences) and navigate to dashboard

       if (token == null || token.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Login succeeded but no token was returned.')),
    );
    return;
  }
  
      Navigator.pushReplacement( context,
  MaterialPageRoute(
    builder: (context) => AdminDashboard(
      token: token,
        adminName: adminName,
        adminId: adminId,               // or from backend
    ),
  ),
);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response['message'] ?? 'Login failed')),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Something went wrong: $e')),
    );
  } finally {
    setState(() {
      _isLoading = false;
    });
  }
}



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView( // added scroll for safety
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset('assets/images/nalco-logo.png'),
              const SizedBox(height: 37),
              const Text(
                ' Mine Safety \nAlert System',
                style: TextStyle(
                  fontSize: 37,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF800000),
                ),
              ),
              const SizedBox(height: 40),
              const Text(
                'Admin Login',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 40),

              // Admin ID
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25.0),
                child: TextField(
                  controller: _usernameController,
                  decoration: InputDecoration(
                    labelText: 'Admin ID',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    floatingLabelBehavior: FloatingLabelBehavior.never,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Password
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25.0),
                child: TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    floatingLabelBehavior: FloatingLabelBehavior.never,
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // Login Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25.0),
                child: ElevatedButton(
                  onPressed: _isLoading ? null : loginAdmin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 16, horizontal: 150),
                    textStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _isLoading ? CircularProgressIndicator(color: Colors.white) : Text('Login'),
                ),
              ),
              const SizedBox(height: 10),

              TextButton(
                onPressed: () {},
                child: Text('Forgot Password'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
