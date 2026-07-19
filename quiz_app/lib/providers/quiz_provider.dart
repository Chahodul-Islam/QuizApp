import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/quiz_model.dart';
import '../models/question_model.dart';

class QuizProvider extends ChangeNotifier {
  List<QuizModel> _quizzes = [];
  List<QuestionModel> _questions = [];
  bool _isLoading = false;

  List<QuizModel> get quizzes => _quizzes;
  List<QuestionModel> get questions => _questions;
  bool get isLoading => _isLoading;

  // -------- FETCH ALL QUIZZES (Admin দেখবে) --------
  Future<void> fetchQuizzes() async {
    _isLoading = true;
    notifyListeners();

    final db = await DBHelper.instance.database;
    final result = await db.query('quizzes', orderBy: 'id DESC');
    _quizzes = result.map((e) => QuizModel.fromMap(e)).toList();

    _isLoading = false;
    notifyListeners();
  }

  // -------- ADD NEW QUIZ --------
  Future<int> addQuiz(QuizModel quiz) async {
    final db = await DBHelper.instance.database;
    final id = await db.insert('quizzes', quiz.toMap());
    await fetchQuizzes();
    return id;
  }

  // -------- DELETE QUIZ (Questions ও cascade এ delete হবে) --------
  Future<void> deleteQuiz(int quizId) async {
    final db = await DBHelper.instance.database;
    await db.delete('quizzes', where: 'id = ?', whereArgs: [quizId]);
    await fetchQuizzes();
  }

  // -------- FETCH QUESTIONS OF A SPECIFIC QUIZ --------
  Future<void> fetchQuestions(int quizId) async {
    _isLoading = true;
    notifyListeners();

    final db = await DBHelper.instance.database;
    final result = await db.query(
      'questions',
      where: 'quizId = ?',
      whereArgs: [quizId],
      orderBy: 'id ASC',
    );
    _questions = result.map((e) => QuestionModel.fromMap(e)).toList();

    _isLoading = false;
    notifyListeners();
  }

  // -------- ADD QUESTION --------
  Future<void> addQuestion(QuestionModel question) async {
    final db = await DBHelper.instance.database;
    await db.insert('questions', question.toMap());
    await fetchQuestions(question.quizId);
    await _updateTotalMarks(question.quizId);
  }

  // -------- DELETE QUESTION --------
  Future<void> deleteQuestion(int questionId, int quizId) async {
    final db = await DBHelper.instance.database;
    await db.delete('questions', where: 'id = ?', whereArgs: [questionId]);
    await fetchQuestions(quizId);
    await _updateTotalMarks(quizId);
  }

  // -------- Quiz এর সব Question এর Marks যোগ করে totalMarks আপডেট করে --------
  Future<void> _updateTotalMarks(int quizId) async {
    final db = await DBHelper.instance.database;
    final result = await db.rawQuery(
      'SELECT SUM(marks) as total FROM questions WHERE quizId = ?',
      [quizId],
    );
    final total = (result.first['total'] as int?) ?? 0;
    await db.update(
      'quizzes',
      {'totalMarks': total},
      where: 'id = ?',
      whereArgs: [quizId],
    );
  }

  // -------- একটা নির্দিষ্ট Quiz এর জন্য Questions Get (User Play করার সময়) --------
  Future<List<QuestionModel>> getQuestionsForQuiz(int quizId) async {
    final db = await DBHelper.instance.database;
    final result = await db.query(
      'questions',
      where: 'quizId = ?',
      whereArgs: [quizId],
    );
    return result.map((e) => QuestionModel.fromMap(e)).toList();
  }

  // -------- SAVE RESULT (Quiz শেষে) --------
  Future<void> saveResult({
    required int userId,
    required int quizId,
    required String quizTitle,
    required int obtainedMarks,
    required int totalMarks,
  }) async {
    final db = await DBHelper.instance.database;
    await db.insert('results', {
      'userId': userId,
      'quizId': quizId,
      'quizTitle': quizTitle,
      'obtainedMarks': obtainedMarks,
      'totalMarks': totalMarks,
      'dateTaken': DateTime.now().toIso8601String(),
    });
  }

  // -------- GET ALL RESULTS OF A USER (Progress History) --------
  Future<List<Map<String, dynamic>>> getUserResults(int userId) async {
    final db = await DBHelper.instance.database;
    return await db.query(
      'results',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );
  }
}