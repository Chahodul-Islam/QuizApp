import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAdmin => _currentUser?.role == 'admin';

  // -------- SIGNUP --------
  Future<bool> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final db = await DBHelper.instance.database;

      // Check if email already exists
      final existing = await db.query(
        'users',
        where: 'email = ?',
        whereArgs: [email.trim().toLowerCase()],
      );

      if (existing.isNotEmpty) {
        _errorMessage = 'এই ইমেইল দিয়ে আগে থেকেই অ্যাকাউন্ট আছে';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final newUser = UserModel(
        name: name.trim(),
        email: email.trim().toLowerCase(),
        password: password,
        role: 'student', // signup সবসময় student role এ হবে
      );

      final id = await db.insert('users', newUser.toMap());
      _currentUser = UserModel.fromMap({...newUser.toMap(), 'id': id});

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'কিছু একটা সমস্যা হয়েছে: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // -------- LOGIN --------
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final db = await DBHelper.instance.database;

      final result = await db.query(
        'users',
        where: 'email = ? AND password = ?',
        whereArgs: [email.trim().toLowerCase(), password],
      );

      if (result.isEmpty) {
        _errorMessage = 'ভুল ইমেইল অথবা পাসওয়ার্ড';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      _currentUser = UserModel.fromMap(result.first);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'কিছু একটা সমস্যা হয়েছে: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // -------- LOGOUT --------
  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}