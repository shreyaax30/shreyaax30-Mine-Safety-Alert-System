import 'dart:convert';
import 'package:http/http.dart' as http;

class EmployeeApiService {
  static const String baseUrl = "http://10.0.2.2:8000/api/employee/dashboard/";
  

  static Future<Map<String, dynamic>> fetchEmployeeDashboard(String token) async {
    final url = Uri.parse(baseUrl);

    final response = await http.get(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to load employee dashboard data");
    }
  }

  Future<void> lodgeSafetyIssue({
  required String token,
  required String department,
  required String issue,
  required String title,
  required String description,
}) async {
  final url = Uri.parse("http://10.0.2.2:8000/api/employee/alerts/create/");

  
 // use correct endpoint!

   final fullMessage = '''
Department: $department
Issue: $issue
Title: $title
Description: $description
''';

  final response = await http.post(

    
    url,
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    },
    body: jsonEncode({
  'title': title,
  'message': fullMessage,
  'department': department,
  'issue_type': issue,
}),
  );

  if (response.statusCode != 201) {
    print('Response body: ${response.body}');
    throw Exception('Failed to submit issue');
  }
}
}