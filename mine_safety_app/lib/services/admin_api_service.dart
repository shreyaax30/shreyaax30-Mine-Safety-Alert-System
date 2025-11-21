import 'dart:convert';
import 'package:http/http.dart' as http;

class AdminApiService {
  static const String baseUrl = 'http://10.0.2.2:8000/api/admin/issues/';

  static Future<List<dynamic>> fetchAllIssues(String token) async {
    final response = await http.get(
      Uri.parse(baseUrl),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load issues');
    }
  }

  static Future<void> markIssueAsResolved(String id, String token) async {
      final baseUrl = 'http://10.0.2.2:8000'; // or your actual backend URL
     final url = Uri.parse('$baseUrl/api/issues/$id/resolve/'); // Adjust endpoint if needed
    final response = await http.patch(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'status': 'resolved'}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update status');
    }
  }

static Future<Map<String, dynamic>> loginAdmin(String username, String password) async {
    final url = Uri.parse('http://10.0.2.2:8000/api/admin/login/');
    
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'admin_id': username,   
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
       final token = body['access'] ?? body['token']; 
      return {
      'status': 'success',
      'token': token,
      'admin_id': body['admin_id'] ?? username,
      'admin_name': body['admin_name'] ?? 'Admin',
    };
    } else {
      return {
        'status': 'error',
        'message': 'Invalid credentials or server error',
      };
    }
  }

  static Future<Map<String, dynamic>> fetchIssueSummary(String token) async {
    final url = Uri.parse('http://127.0.0.1:8000/api/issues/summary/'); // use your backend URL
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Token $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to fetch issue summary');
    }
  }
}



