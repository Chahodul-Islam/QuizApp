import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/quiz_provider.dart';
import '../../models/quiz_model.dart';
import '../../utils/app_colors.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/custom_button.dart';
import 'manage_quiz_screen.dart';

class AddQuizScreen extends StatefulWidget {
  const AddQuizScreen({super.key});

  @override
  State<AddQuizScreen> createState() => _AddQuizScreenState();
}

class _AddQuizScreenState extends State<AddQuizScreen> {
  final _titleController = TextEditingController();
  final _subjectController = TextEditingController();
  int _selectedTime = 10; // seconds per question
  bool _isSaving = false;

  final List<int> _timeOptions = [5, 10, 15, 20, 30];

  Future<void> _saveQuiz() async {
    if (_titleController.text.trim().isEmpty ||
        _subjectController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Title এবং Subject দাও')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final quiz = QuizModel(
      title: _titleController.text.trim(),
      subject: _subjectController.text.trim(),
      timePerQuestion: _selectedTime,
      totalMarks: 0,
      createdBy: 'admin',
    );

    final quizId = await Provider.of<QuizProvider>(context, listen: false)
        .addQuiz(quiz);

    if (!mounted) return;
    setState(() => _isSaving = false);

    final savedQuiz = QuizModel(
      id: quizId,
      title: quiz.title,
      subject: quiz.subject,
      timePerQuestion: quiz.timePerQuestion,
      totalMarks: 0,
      createdBy: quiz.createdBy,
    );

    // সরাসরি Manage Quiz Screen এ নিয়ে যাচ্ছি, যাতে Admin এখনই প্রশ্ন যোগ করতে পারে
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => ManageQuizScreen(quiz: savedQuiz)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('নতুন Quiz তৈরি করো')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Quiz Title', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            CustomTextField(
              controller: _titleController,
              hintText: 'যেমন: General Knowledge Quiz',
              icon: Icons.title,
            ),
            const SizedBox(height: 20),
            const Text('Subject', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            CustomTextField(
              controller: _subjectController,
              hintText: 'যেমন: Computer Science',
              icon: Icons.subject,
            ),
            const SizedBox(height: 20),
            const Text('প্রতি প্রশ্নের জন্য সময় (Timer)',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              children: _timeOptions.map((t) {
                final isSelected = _selectedTime == t;
                return ChoiceChip(
                  label: Text('$t sec'),
                  selected: isSelected,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textDark,
                    fontWeight: FontWeight.w600,
                  ),
                  backgroundColor: Colors.white,
                  onSelected: (_) => setState(() => _selectedTime = t),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
            CustomButton(
              text: 'পরবর্তী ধাপ (প্রশ্ন যোগ করো)',
              isLoading: _isSaving,
              onPressed: _saveQuiz,
            ),
          ],
        ),
      ),
    );
  }
}