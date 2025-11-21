import 'package:flutter/material.dart';
import 'package:mine_safety_app/providers/auth_provider.dart';
import 'package:provider/provider.dart';

class EmployeeSignup extends StatelessWidget {
  const EmployeeSignup({super.key});
  

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    return Scaffold(
     body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
              const SizedBox(height: 120),
              Image.asset('assets/images/nalco-logo.png'),
              const SizedBox(height: 37),
              const Text(
                ' Mine Safety \nAlert System',
                style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: Color(0xFF800000),
              ),
           ),
           const SizedBox(height: 40),
           const Text(
                'Employee Registration',
                style: TextStyle( fontSize: 35, fontWeight: FontWeight.w600, ),
           ),

            const SizedBox(height: 40),

            // Name field
           Flexible(
             child: SingleChildScrollView(
              child : Column(
                children: [
             Padding(
               padding: const EdgeInsets.symmetric(horizontal: 25.0),
               child: TextField(
                onChanged: (value) => authProvider.setFullName(value),
                decoration: InputDecoration(
                  labelText: 'Full Name',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  floatingLabelBehavior: FloatingLabelBehavior.never
                ),
               ),
             ),
               const SizedBox(height: 20),
             // employee id field
             Padding(
               padding: const EdgeInsets.symmetric(horizontal: 25.0),
               child: TextField(
                onChanged: (value) => authProvider.setEmployeeId(value),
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
                onChanged: (value) => authProvider.setPassword(value),
                decoration: InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  floatingLabelBehavior: FloatingLabelBehavior.never
                ),
                 obscureText: true,
               ),
             ),
                       
              const SizedBox(height: 20),
             // password field
             Padding(
               padding: const EdgeInsets.symmetric(horizontal: 25.0),
               child: TextField(
                onChanged: (value) => authProvider.setConfirmPassword(value),
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Confirm Password',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  floatingLabelBehavior: FloatingLabelBehavior.never
                ),
               ),
             ),
             const SizedBox(height: 30),
             Padding(
               padding: const EdgeInsets.symmetric(horizontal: 25.0),
               child: SizedBox(
                width: double.infinity,
                 child: ElevatedButton(
                  onPressed:() async{
                    await authProvider.signup(context);
                  },      
                   style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    textStyle: TextStyle(fontSize: 20,fontWeight: FontWeight.bold,),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))
                    ),
                 child: Text('Sign Up')
                 ),
               ),
             ),
             const SizedBox(height: 20),
             
             //forget password button
             TextButton(
              onPressed: () async{
              }, 
              child: Text('Forgot Password')
              ),
              //sign up link
             Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
              Text("            Already have an account?"),
              TextButton(
              onPressed: (){
                Navigator.pop(context);
             },
             child: Text(
             "Login",
             style: TextStyle(
             color: Colors.blue, // Optional: make it stand out
             fontWeight: FontWeight.bold,
                      ),
                    ),
                  ), 
                ],
             ),
                ],
             ),
             ),
           ),
           SizedBox(height: 100),
        ],
      ),
     ),
    );
  }
}