import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:mine_safety_app/providers/auth_provider.dart';
import 'package:mine_safety_app/providers/employee_provider.dart';
import 'package:mine_safety_app/screens/employee/employee_signup.dart';
import 'package:provider/provider.dart';

class EmployeeLoginScreen extends StatefulWidget {
  const EmployeeLoginScreen({super.key});

  @override
  State<EmployeeLoginScreen> createState() => _EmployeeLoginScreenState();
}

class _EmployeeLoginScreenState extends State<EmployeeLoginScreen> {
  final TextEditingController idController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void dispose() {
    idController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                 const SizedBox(height: 24),
                 Image.asset('assets/images/nalco-logo.png'),
                    const SizedBox(height: 37),
                    const Text(
                      ' Mine Safety \nAlert System',
                      style: TextStyle(
                      fontSize: 35,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF800000),
                    ),
                 ),
                 const SizedBox(height: 40),
                 const Text(
                      'Employee Login',
                      style: TextStyle( fontSize: 35, fontWeight: FontWeight.w600, ),
                 ),
                 const SizedBox(height: 40),
                 // employee id field
                 Padding(
                   padding: const EdgeInsets.symmetric(horizontal: 25.0),
                   child: TextField(
                    controller: idController,
                    decoration: InputDecoration(
                      labelText: 'Employee ID',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      floatingLabelBehavior: FloatingLabelBehavior.never
                    ),
                   ),
                 ),
                 const SizedBox(height: 20),
                 // password field
                 Padding(
                   padding: const EdgeInsets.symmetric(horizontal: 25.0),
                   child: TextField(
                    controller: passwordController,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                    ),
                    obscureText: true,
                   ),
                 ),
                 const SizedBox(height: 30),
                 SizedBox(
                   width: double.infinity,
                   child: ElevatedButton(
                    onPressed:() async{
                       final authProvider = Provider.of<AuthProvider>(context, listen: false);
                       final empProvider = Provider.of<EmployeeProvider>(context, listen: false);
            
                         final loginResponse = await authProvider.login(
                            idController.text.trim(),
                           passwordController.text.trim(),
                            context,
                            );
            
                       if (loginResponse != null) {
                        final token = loginResponse['token'];
                        final employeeId = loginResponse['employeeId'];
                       
                         // Store employee ID
                        empProvider.employeeId = employeeId;

                       // Load dashboard
                          await empProvider.loadDashboard(token);
                        
                         // Navigate to the next page if login is successful
                         Navigator.pushReplacementNamed(context, '/employeeDashboard');
                        } else {
                        // Show an error dialog/snackbar
                        ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Login failed')),
                       );
                     }
                    },      
                     style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 16),
                      textStyle: TextStyle(fontSize: 20,fontWeight: FontWeight.bold,),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))
                      ),
                   child: Text('Login')
                   ),
                 ),
                 const SizedBox(height: 10),
            
                 //forget password button
                 TextButton(
                  onPressed: (){
            
                  }, 
                  child: Text('Forgot Password')
                  ),
                  //sign up link
                 Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                  Text("            Don’t have an account?"),
                  TextButton(
                  onPressed: () {
                 Navigator.of(context).push(MaterialPageRoute(builder: (context) => EmployeeSignup()));
                 },
                 child: Text(
                 "Sign Up",
                 style: TextStyle(
                 color: Colors.blue, // Optional: make it stand out
                 fontWeight: FontWeight.bold,
               ),
             ),
                 ),
               ],
            )
            
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}