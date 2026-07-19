import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static final DBHelper instance = DBHelper._internal();
  static Database? _database;

  DBHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'quiz_master.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Users Table
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        role TEXT NOT NULL
      )
    ''');

    // Quizzes Table
    await db.execute('''
      CREATE TABLE quizzes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        subject TEXT NOT NULL,
        timePerQuestion INTEGER DEFAULT 10,
        totalMarks INTEGER NOT NULL,
        createdBy TEXT NOT NULL
      )
    ''');

    // Questions Table
    await db.execute('''
      CREATE TABLE questions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        quizId INTEGER NOT NULL,
        questionText TEXT NOT NULL,
        optionA TEXT NOT NULL,
        optionB TEXT NOT NULL,
        optionC TEXT NOT NULL,
        optionD TEXT NOT NULL,
        correctAnswer TEXT NOT NULL,
        marks INTEGER DEFAULT 1,
        FOREIGN KEY (quizId) REFERENCES quizzes (id) ON DELETE CASCADE
      )
    ''');

    // Results Table
    await db.execute('''
      CREATE TABLE results (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        quizId INTEGER NOT NULL,
        quizTitle TEXT NOT NULL,
        obtainedMarks INTEGER NOT NULL,
        totalMarks INTEGER NOT NULL,
        dateTaken TEXT NOT NULL,
        FOREIGN KEY (userId) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    // Default Admin Account তৈরি (প্রথমবার app চালু হলে থাকবে)
    await db.insert('users', {
      'name': 'Admin',
      'email': 'admin@quiz.com',
      'password': 'admin123',
      'role': 'admin',
    });
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}