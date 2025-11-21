import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mine_safety_app/services/admin_api_service.dart';

class AdminDashboard extends StatefulWidget {
  final String token;
  final String adminName;
  final String adminId;

  const AdminDashboard({
    super.key,
    required this.token,
    required this.adminName,
    required this.adminId,
  });

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  List<dynamic> issues = [];
  int pendingCount = 0;
  int resolvedCount = 0;

  @override
  void initState() {
    super.initState();
    fetchIssues();
  }

  Future<void> fetchIssues() async {
    final url = Uri.parse("http://10.0.2.2:8000/api/admin/issues/");

    final response = await http.get(url, headers: {
      'Authorization': 'Bearer ${widget.token}'
    });

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      setState(() {
        issues = data;
        pendingCount = issues.where((e) => e['status'] == 'pending').length;
        resolvedCount = issues.where((e) => e['status'] == 'resolved').length;
      });
    } else {
      print('Failed to fetch issues: ${response.statusCode} ${response.body}');
    }
  }

Future<void> markAsResolved(int index) async {
  print("Marking issue as resolved...");
  final issueId = issues[index]['id'];
  final url = Uri.parse("http://10.0.2.2:8000/api/issues/$issueId/resolve/");

  final response = await http.post(
    url,
    headers: {'Authorization': 'Bearer ${widget.token}',
      'Content-Type': 'application/json',},
      body: jsonEncode({}),
  );

  print("Status Code: ${response.statusCode}");
  print("Response Body: ${response.body}");

  if (response.statusCode == 200) {
    setState(() {
      issues[index]['status'] = 'resolved';
      pendingCount--;
      resolvedCount++;
    });
    fetchIssues();
  } else {
    print('Failed to update issue');
  }
}


  @override
  Widget build(BuildContext context) {
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8F4F4),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🔴 Top Bar Styled Like Employee UI
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF800000),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Mine Safety Alert System",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF800000),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      ),
                      child: const Text("Log out"),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _buildProfileCard(),
              const SizedBox(height: 20),
              _buildStatusRow(),
              const SizedBox(height: 35),
              const Text("Reported Alerts", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.builder(
                  itemCount: issues.length,
                  itemBuilder: (context, index) => _buildIssueCard(index),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard() {
    return Card(
      color: const Color.fromARGB(255, 239, 238, 238),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
  color: const Color(0xFF800000), // or any dark color
  child: const Icon(Icons.person, size: 40, color: Colors.white),
),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Hi, ${widget.adminName}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text("Admin ID: ${widget.adminId}", style: const TextStyle(color: Color.fromARGB(255, 104, 104, 104))),

              ],
            ),
          ],
        ),
      ),
    );
  }

Widget _buildStatusRow() {
  return Row(
    children: [
      Expanded(
        child: _summaryCount(
          "Pending Issues",
          pendingCount,
          Colors.orange,
          Icons.warning_amber_outlined,
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: _summaryCount(
          "Resolved Issues",
          resolvedCount,
          Colors.green,
          Icons.check_circle,
        ),
      ),
    ],
  );
}


  Widget _buildIssueCard(int index) {
    final issue = issues[index];
    final statusColor = issue['status'] == 'pending' ? Colors.orange : Colors.green;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        title: Text(issue['title'], style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                issue['status'] == 'pending' ? Icons.access_time : Icons.check_circle,
                color: statusColor,
                size: 14,
              ),
                              const SizedBox(width: 4),
                Text(issue['status'], style: TextStyle(color: statusColor)),
              ],
            ),
            Text("Date: 25-07-2025", style: const TextStyle(fontSize: 12)),
            Text("Created by: shreya", style: const TextStyle(fontSize: 12)),
          ],
        ),
        trailing: TextButton(
          child: const Text("View Details"),
          onPressed: () => _showIssueDetailsDialog(issue, index),
        ),
      ),
    );
  }

  void _showIssueDetailsDialog(dynamic issue, int index) {
     print('Issue data: $issue');
     final DateTime? createdAt = issue['created_at'] != null
      ? DateTime.tryParse(issue['created_at'])
      : null;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(issue['title']),
        content: SingleChildScrollView(
          
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Text("Date: ${createdAt != null ? "${createdAt.day}-${createdAt.month}-${createdAt.year}" : 'N/A'}"),
              Text("Time: ${createdAt != null ? "${createdAt.hour}:${createdAt.minute.toString().padLeft(2, '0')}" : 'N/A'}"),
              Text("Status: ${issue['status']}"),
              Text("Department: ${issue['Department'] ?? 'N/A'}"),
              Text("Issue Type: ${issue['title'] ?? 'N/A'}"),
              Text("Description: ${issue['description'] ?? 'Not submitted'}"),
              const SizedBox(height: 10),
              Text("Employee ID: 2333"),
              Text("Employee Name: shreya"),
            ],
          ),
        ),
        actions: [
          if (issue['status'] == 'pending')
            TextButton(
              onPressed: () async{
                     await AdminApiService.markIssueAsResolved(issue['id'].toString(), widget.token);
                     
                     //Update the issues list
                     List<dynamic> updatedIssues = await AdminApiService.fetchAllIssues(widget.token);

                     //  Fetch updated summary counts
                   Map<String, dynamic> updatedSummary = await AdminApiService.fetchIssueSummary(widget.token);

               setState(() {
                 issues = updatedIssues; // 'issues' must be your state variable in the widget
                 issues = updatedIssues;
                  pendingCount = updatedSummary['pending'] ?? 0;
                  resolvedCount = updatedSummary['resolved'] ?? 0;
                   });

                
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Issue marked as resolved")),
            );
                Navigator.of(context).pop();
              },
              child: const Text("✔ Mark as Resolved"),
            ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Close"),
          )
        ],
      ),
    );
  }



   Widget _summaryCount(String title, int count, Color color, IconData icon) {
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 12),
    decoration: BoxDecoration(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: color),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '$count',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: color,
          ),
          textAlign: TextAlign.center,
        ),
      ], 
    ),
  );
}
}
