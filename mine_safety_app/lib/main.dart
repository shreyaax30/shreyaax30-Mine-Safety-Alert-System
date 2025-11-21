import 'package:flutter/material.dart';
import 'package:mine_safety_app/providers/auth_provider.dart';
import 'package:mine_safety_app/providers/employee_provider.dart';
import 'package:mine_safety_app/providers/user_provider.dart';
import 'package:mine_safety_app/screens/admin/admin_dashboard.dart';
import 'package:mine_safety_app/screens/employee/employee_dashboard.dart';
import 'package:mine_safety_app/screens/home_screen.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context)=>UserProvider()),
        ChangeNotifierProvider(create: (context)=>AuthProvider()),
        ChangeNotifierProvider(create: (context) => EmployeeProvider()),
        
      ],
      child: MaterialApp(
        title: 'Mine Safety App',
        debugShowCheckedModeBanner: false, // Removes debug banner
        initialRoute: '/',
        routes: {
          '/home': (context) => const HomeScreen(),
          '/employeeDashboard': (context) => const EmployeeDashboard(),  // explicitly defined route
          // Add other named routes here if needed in the future
        },
        home: const HomeScreen(), //tells flutter that LandingScreen is the first page to show
      ),
    );
  }
}
