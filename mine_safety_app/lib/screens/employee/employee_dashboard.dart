import 'package:flutter/material.dart';
import 'package:mine_safety_app/providers/auth_provider.dart';
import 'package:mine_safety_app/providers/employee_provider.dart';
import 'package:mine_safety_app/services/employee_api_service.dart';
import 'package:provider/provider.dart';
import 'package:mine_safety_app/database/alert_database.dart';


class EmployeeDashboard extends StatefulWidget {
  const EmployeeDashboard({super.key});

  @override
  State<EmployeeDashboard> createState() => _EmployeeDashboardState();
}

class _EmployeeDashboardState extends State<EmployeeDashboard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async{
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final empProv = Provider.of<EmployeeProvider>(context, listen: false);
      empProv.loadDashboard(auth.token!);
    });
  }

  @override
  Widget build(BuildContext context) {
    final emp = Provider.of<EmployeeProvider>(context, listen: false);

    if (emp.loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (emp.error != null) {
      return Scaffold(
        body: Center(child: Text('Error: ${emp.error}')),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Top App Bar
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
                      'Mine Safety Alert System',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF800000),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      ),
                      onPressed: () {
                        // Handle logout here
                        Navigator.pop(context);
                      },
                      child: const Text('Log out'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Profile Card
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ListTile(
                    leading: const CircleAvatar(
                      radius: 24,
                      backgroundColor: Color(0xFF800000),
                      child: Icon(Icons.person, color: Colors.white, size: 30),
                    ),
                    title: Text('Hi, ${emp.fullName ?? ''}',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('Employee ID: ${emp.employeeId ?? ''}'),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Summary Cards Row
              Consumer<EmployeeProvider>(
                  builder: (context, emp, child) {
                    return Row(
                      children: [
                        Expanded(
                          child: _summaryCount(
                            "Pending",
                            emp.pending, // 👈 real-time from provider
                            Colors.orange,
                            Icons.hourglass_empty,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _summaryCount(
                            "Resolved",
                            emp.resolved, // 👈 real-time from provider
                            Colors.green,
                            Icons.check_circle,
                          ),
                        ),
                      ],
                    );
                  },
                  ),

              const SizedBox(height: 20),

              // Lodge Issue Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF800000),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    _showLodgeIssueSheet(context);
                  },
                  icon: const Icon(Icons.report_problem),
                  label: const Text(
                    'Lodge Safety Issue',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),

              const SizedBox(height: 25),

// My Issues Title
Align(
  alignment: Alignment.centerLeft,
  child: Text(
    'My Issues',
    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
  ),
),

const SizedBox(height: 14),

// Scrollable Issues List (Fixed height container)
Expanded(
  child: ListView.builder(
    itemCount: emp.issues.length, // replace with your actual list
    itemBuilder: (context, index) {
      final issue = emp.issues[index]; // your issue model
      return _issueCard(issue);
    },
  ),
),
            ],
          ),
        ),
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

void _showLodgeIssueSheet(BuildContext context) {
  final departments = {
    'Mining': [
      'Width of the Haul Road (Gradient and Visibility)',
      'Embankment and Bund issue',
      'OB and Coal formation issue',
      'PPE Kit issue',
    ],
    'Mechanical': [
      'Breakdown of Excavators, Trippers, Dozers, Graders and Surface Miners',
      'Workshop Maintenance issue',
    ],
    'Electrical': [
      'Fore insulation and fighting equipment issue',
      'Issue in water pumps',
      'Issue in 33 KV wires',
      'Issue in High tension and Low tension cable lines',
    ],
    'Other': ['Other'],
  };

  String selectedDept = 'Mining';
  String selectedIssue = '';
  final titleController = TextEditingController();
  final descController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  showModalBottomSheet(
    isScrollControlled: true,
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          final showTitleField =
              selectedDept == 'Other' || selectedIssue == 'Other';

          return SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                left: 16,
                right: 16,
                top: 20,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Lodge Safety Issue',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),

                      // Department Dropdown
                      DropdownButtonFormField<String>(
                        decoration:
                            const InputDecoration(labelText: 'Department'),
                        value: selectedDept,
                        items: departments.keys
                            .map((dept) => DropdownMenuItem(
                                value: dept, child: Text(dept)))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              selectedDept = val;
                              selectedIssue = '';
                            });
                          }
                        },
                      ),

                      const SizedBox(height: 12),

                      // Issue Type Dropdown
                      DropdownButtonFormField<String>(
                        decoration:
                            const InputDecoration(labelText: 'Issue Type'),
                        isExpanded: true,
                        value: selectedIssue.isEmpty ? null : selectedIssue,
                        items: departments[selectedDept]!
                            .map((issue) => DropdownMenuItem(
                                value: issue, child: Text(issue)))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              selectedIssue = val;
                            });
                          }
                        },
                      ),

                      const SizedBox(height: 12),

                      // Conditional Short Title field
                      if (showTitleField)
                        TextFormField(
                          controller: titleController,
                          decoration: const InputDecoration(
                              labelText: 'Short Title'),
                          validator: (val) {
                            if (showTitleField &&
                                (val == null || val.trim().isEmpty)) {
                              return 'Please provide a short title';
                            }
                            return null;
                          },
                        ),

                      if (showTitleField) const SizedBox(height: 12),

                      // Description field
                      TextFormField(
                        controller: descController,
                        maxLines: 3,
                        decoration:
                            const InputDecoration(labelText: 'Description'),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Please enter a description';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      // Submit Button
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF800000),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              vertical: 14, horizontal: 20),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {

                            final newAlert = Alert(
                              department: selectedDept,
                              issue: selectedIssue,
                              title: showTitleField? titleController.text.trim(): selectedIssue,
                              description: descController.text,
                            );

                            final token = Provider.of<AuthProvider>(context, listen: false).token;
                            final empId = Provider.of<EmployeeProvider>(context, listen: false).employeeId!;

                            if (token != null) {
                              print('DEBUG: Submitting with employeeId $empId');
                                await EmployeeApiService().lodgeSafetyIssue(
                                  token: token,
                                  department: selectedDept,
                                  issue: selectedIssue,
                                  title: showTitleField ? titleController.text : selectedIssue,
                                  description: descController.text,
                                );

                                // 🔁 Reload the dashboard to reflect the new issue
                                    final empProv = Provider.of<EmployeeProvider>(context, listen: false);
                                     await empProv.loadDashboard(token);

                                      ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Issue submitted')),
                                       );

                                       Navigator.pop(context);
                                       } else {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                       const SnackBar(content: Text('Error: You are not logged in')),
                                         );
                                         }
                                     }  },
                                   icon: const Icon(Icons.send),
                                   label: const Text('Submit'),
                         ),
                       ],
                     ),
                   ),
                 ),
            ),
          );
        },
      );
    },
  );
}


  Widget _issueCard(IssueModel issue) {
  Color statusColor;
  IconData icon;
  switch (issue.status.toLowerCase()) {
    case 'pending':
      statusColor = Colors.orange;
      icon = Icons.hourglass_empty;
      break;
    case 'resolved':
      statusColor = Colors.green;
      icon = Icons.check_circle;
      break;
    default:
      statusColor = Colors.grey;
      icon = Icons.help_outline;
  }

  return Card(
    margin: const EdgeInsets.symmetric(vertical: 6),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    elevation: 1.5,
    child: Padding(
      padding: const EdgeInsets.all(12.0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  issue.title,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(icon, size: 16, color: statusColor),
                    const SizedBox(width: 4),
                    Text(
                      issue.status,
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      _formatDate(issue.date), // format as 'Apr 10, 2024' etc.
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: Colors.grey.shade800,
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
              elevation: 0,
            ),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  title: Text(
                    '🧾 ${issue.title}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('📅 Date Submitted: ${_formatDate(issue.date)}'),
                      Text('⚙️ Status: ${issue.status}'),
                      if (issue.department.trim().isNotEmpty && issue.department.toLowerCase() != 'other')
                     Text('🏢 Department: ${issue.department}'),

                       // Show issue type only if it's not 'Other'
                       if (issue.issueType.trim().toLowerCase() != 'other')
                      Text('📝 Issue Type: ${issue.issueType}'),

                      const Text('✉️ Description:'),
                      Text(
                        _cleanDescription(issue.description),
                         style: const TextStyle(color: Colors.black87),
    ),
                      Text('🕓 Submitted at: ${issue.time ?? 'N/A'}'),
                    ],
                  ),
                  actions: [
                    TextButton(
                      child: const Text('Close'),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              );
            },
            child: const Text('View Details', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    ),
  );
}

String _formatDate(String? date) {
  if (date == null || date.isEmpty) return 'Unknown';
  try {
    final parsed = DateTime.parse(date);
    return '${_monthShort(parsed.month)} ${parsed.day}, ${parsed.year}';
  } catch (_) {
    return 'Unknown';
  }
}

String _monthShort(int month) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];
  return months[month - 1];
}

String _cleanDescription(String? desc) {
  if (desc == null) return 'No description.';
  
  // Remove lines like "Department:", "Issue:", "Title:" if they exist in older data
  final lines = desc.split('\n').where((line) {
    final lower = line.toLowerCase();
    return !(lower.startsWith('department:') || lower.startsWith('issue:') || lower.startsWith('title:'));
  }).toList();

  return lines.isEmpty ? 'No description.' : lines.join('\n').trim();
}


}
