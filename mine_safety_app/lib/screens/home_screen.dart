import 'package:flutter/material.dart';
import 'package:mine_safety_app/providers/user_provider.dart';
import 'package:mine_safety_app/screens/admin/admin_login_screen.dart';
import 'package:mine_safety_app/screens/employee/employee_login_screen.dart';
import 'package:provider/provider.dart';
import 'package:mine_safety_app/screens/admin/admin_login_screen.dart';


class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child:Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
              Image.asset('assets/images/nalco-logo.png'),
              const SizedBox(height: 100),
              const Text(
                ' Mine Safety \nAlert System',
                style: TextStyle(
                fontSize: 35,
                fontWeight: FontWeight.w900,
                
              ),
           ),
           
           const SizedBox(height: 90,),

           //employee button
           ElevatedButton(
            onPressed: (){
              //save role to provider
              Provider.of<UserProvider>(context, listen: false).setUser('employee');
              //navigate to login page
              Navigator.of(context).push(MaterialPageRoute(builder: (context) => EmployeeLoginScreen()));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF42A5F5),
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              elevation: 6.0,
              fixedSize: Size(230, 60),
            ),
            child: Text('Employee', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),),
            
            ),
            const SizedBox(height: 29,),

            //admin button
           ElevatedButton(
            onPressed: (){
             //save role to provider
              Provider.of<UserProvider>(context, listen: false).setUser('admin');
              //navigate to login page
              Navigator.of(context).push(MaterialPageRoute(builder: (context) => AdminLoginScreen()));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color.fromARGB(255, 245, 123, 92),
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              elevation: 6.0,
              fixedSize: Size(230, 60),
            ),
            child: Row(
              children: [
                Icon(Icons.admin_panel_settings, size: 35, color: Colors.white,),
                Text(' '),
                Text('Admin', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),),
              ],
            ),
            ),
          ]
      ),
        ) 
    );
  }
}
