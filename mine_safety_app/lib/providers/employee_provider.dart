import 'package:flutter/foundation.dart';
import '/services/employee_api_service.dart';

class EmployeeProvider with ChangeNotifier {
  String? fullName;
 String? employeeId;
  int pending = 0, resolved = 0;
  List<dynamic> recentAlerts = [];

  bool loading = false;
  String? error;
  List<IssueModel> issues = [];

  Future<void> loadDashboard(String token) async {
    loading = true;
    notifyListeners();

    try {
      final data = await EmployeeApiService.fetchEmployeeDashboard(token);
      print("DASHBOARD RESPONSE: $data");

      fullName   = data['employee']['fullName'];
      employeeId = data['employee']['employee_id'].toString();
      pending    = data['status_counts']['pending'];
      resolved   = data['status_counts']['resolved'];
      recentAlerts = data['alerts'];

      issues = data['alerts'].map<IssueModel>((alert) {
  return IssueModel(
    title: alert['title'] ?? 'No title',
    status: alert['status'] ?? 'Pending',
    date: alert['created_at'] ?? 'Unknown',   // ✅ FIXED LINE
    department: alert['department'] ?? 'Unknown',
    issueType: alert['issue_type'] ?? 'Unknown',
    description: alert['message'] ?? 'No description',
    time: alert['created_at'] ?? 'N/A',
  );
}).toList();

      error = null;
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}

class IssueModel {
  final String title;
  final String status;
  final String date;
  final String department;
  final String issueType;
  final String description;
  final String time;

  IssueModel({
    required this.title,
    required this.status,
    required this.date,
    required this.department,
    required this.issueType,
    required this.description,
    required this.time,
  });
}
