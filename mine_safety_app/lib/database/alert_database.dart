import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class Alert {
  final int? id;
  final String department;
  final String issue;
  final String title;
  final String description;

  Alert({
    this.id,
    required this.department,
    required this.issue,
    required this.title,
    required this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'department': department,
      'issue': issue,
      'title': title,
      'description': description,
    };
  }

  factory Alert.fromMap(Map<String, dynamic> map) {
    return Alert(
      id: map['id'],
      department: map['department'],
      issue: map['issue'],
      title: map['title'],
      description: map['description'],
    );
  }
}

class AlertDatabase {
  static final AlertDatabase instance = AlertDatabase._init();
  static Database? _database;

  AlertDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('alerts.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE alerts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        department TEXT,
        issue TEXT,
        title TEXT,
        description TEXT
      )
    ''');
  }

  Future<void> insertAlert(Alert alert) async {
    final db = await instance.database;
    await db.insert('alerts', alert.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Alert>> getAllAlerts() async {
    final db = await instance.database;
    final result = await db.query('alerts');
    return result.map((e) => Alert.fromMap(e)).toList();
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
