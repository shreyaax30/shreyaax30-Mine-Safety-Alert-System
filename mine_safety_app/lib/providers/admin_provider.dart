class Alert {
  final int id;
  final String title;
  final String message;
  final String fullName;
  final int employeeId;
  final String createdAt;
  final String status;
  final String? resolvedAt;

  Alert({
    required this.id,
    required this.title,
    required this.message,
    required this.fullName,
    required this.employeeId,
    required this.createdAt,
    required this.status,
    this.resolvedAt,
  });

  factory Alert.fromJson(Map<String, dynamic> json) {
    return Alert(
      id: json['id'],
      title: json['title'],
      message: json['message'],
      fullName: json['employee']['fullName'], // adjust as per your backend
      employeeId: json['employee']['id'],
      createdAt: json['created_at'],
      status: json['status'],
      resolvedAt: json['resolved_at'],
    );
  }
}
