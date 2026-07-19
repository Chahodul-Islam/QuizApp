import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/quiz_provider.dart';
import '../../models/quiz_model.dart';
import '../../models/question_model.dart';
import '../../utils/app_colors.dart';
import 'result_screen.dart';

class QuizPlayScreen extends StatefulWidget {
  final QuizModel quiz;
  const QuizPlayScreen({super.key, required this.quiz});

  @override
  State<QuizPlayScreen> createState() => _QuizPlayScreenState();
}

class _QuizPlayScreenState extends State<QuizPlayScreen> {
  List<QuestionModel> _questions = [];
  bool _isLoading = true;

  int _currentIndex = 0;
  int _score = 0;
  String? _selectedOption;
  bool _answered = false;

  late int _timeLeft;
  Timer? _timer;

  final List<Map<String, dynamic>> _reviewLog = []; // প্রতিটা প্রশ্নের ফলাফল রাখবে

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    final quizProvider = Provider.of<QuizProvider>(context, listen: false);
    final result = await quizProvider.getQuestionsForQuiz(widget.quiz.id!);
    setState(() {
      _questions = result;
      _isLoading = false;
    });
    if (_questions.isNotEmpty) _startTimer();
  }

  void _startTimer() {
    _timeLeft = widget.quiz.timePerQuestion;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft <= 1) {
        timer.cancel();
        _handleTimeUp();
      } else {
        setState(() => _timeLeft--);
      }
    });
  }

  void _handleTimeUp() {
    if (_answered) return;
    // সময় শেষ হলে ভুল/না-দেওয়া হিসেবে গণনা হবে
    _submitAnswer(null);
  }

  void _submitAnswer(String? selected) {
    if (_answered) return;

    final currentQuestion = _questions[_currentIndex];
    final isCorrect = selected == currentQuestion.correctAnswer;

    setState(() {
      _answered = true;
      _selectedOption = selected;
      if (isCorrect) _score += currentQuestion.marks;
    });

    _reviewLog.add({
      'question': currentQuestion.questionText,
      'selected': selected,
      'correct': currentQuestion.correctAnswer,
      'isCorrect': isCorrect,
    });

    _timer?.cancel();

    // দেড় সেকেন্ড পর পরের প্রশ্নে যাবে (উত্তর highlight দেখানোর জন্য একটু বিরতি)
    Future.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      _goToNext();
    });
  }

  void _goToNext() {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _answered = false;
        _selectedOption = null;
      });
      _startTimer();
    } else {
      _finishQuiz();
    }
  }

  Future<void> _finishQuiz() async {
    _timer?.cancel();
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final quizProvider = Provider.of<QuizProvider>(context, listen: false);

    await quizProvider.saveResult(
      userId: auth.currentUser!.id!,
      quizId: widget.quiz.id!,
      quizTitle: widget.quiz.title,
      obtainedMarks: _score,
      totalMarks: widget.quiz.totalMarks,
    );

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          quizTitle: widget.quiz.title,
          obtainedMarks: _score,
          totalMarks: widget.quiz.totalMarks,
          totalQuestions: _questions.length,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Color _optionColor(String letter) {
    if (!_answered) return Colors.white;
    final currentQuestion = _questions[_currentIndex];
    if (letter == currentQuestion.correctAnswer) return AppColors.success;
    if (letter == _selectedOption) return AppColors.error;
    return Colors.white;
  }

  Widget _optionTile(String letter, String text) {
    final currentQuestion = _questions[_currentIndex];
    final isSelected = _selectedOption == letter;
    final bgColor = _optionColor(letter);
    final isHighlighted = _answered &&
        (letter == currentQuestion.correctAnswer || isSelected);

    return GestureDetector(
      onTap: _answered ? null : () => _submitAnswer(letter),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isHighlighted ? bgColor : AppColors.textGrey.withOpacity(0.2),
            width: 1.4,
          ),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor:
              isHighlighted ? Colors.white.withOpacity(0.3) : AppColors.background,
              child: Text(
                letter,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isHighlighted ? Colors.white : AppColors.textDark,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 14,
                  color: isHighlighted ? Colors.white : AppColors.textDark,
                  fontWeight: isHighlighted ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.quiz.title)),
        body: const Center(child: Text('এই Quiz এ কোনো প্রশ্ন নেই')),
      );
    }

    final currentQuestion = _questions[_currentIndex];
    final progress = (_currentIndex + 1) / _questions.length;

    return WillPopScope(
      onWillPop: () async {
        final leave = await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text('Quiz ছেড়ে যাবে?'),
            content: const Text('এখন বের হলে তোমার এই attempt এর ফলাফল সেভ হবে না।'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('থাকো'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('বের হও', style: TextStyle(color: AppColors.error)),
              ),
            ],
          ),
        );
        return leave ?? false;
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text('প্রশ্ন ${_currentIndex + 1}/${_questions.length}'),
          automaticallyImplyLeading: false,
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: AppColors.background,
                  valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                ),
              ),
              const SizedBox(height: 20),
              // Timer
              Align(
                alignment: Alignment.centerRight,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: _timeLeft <= 3 ? AppColors.error : AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.timer, color: Colors.white, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        '$_timeLeft s',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Question card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  currentQuestion.questionText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Options
              Expanded(
                child: ListView(
                  children: [
                    _optionTile('A', currentQuestion.optionA),
                    _optionTile('B', currentQuestion.optionB),
                    _optionTile('C', currentQuestion.optionC),
                    _optionTile('D', currentQuestion.optionD),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}