import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/quiz_provider.dart';
import '../../models/quiz_model.dart';
import '../../models/question_model.dart';
import '../../utils/app_colors.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/custom_button.dart';

class ManageQuizScreen extends StatefulWidget {
  final QuizModel quiz;
  const ManageQuizScreen({super.key, required this.quiz});

  @override
  State<ManageQuizScreen> createState() => _ManageQuizScreenState();
}

class _ManageQuizScreenState extends State<ManageQuizScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<QuizProvider>(context, listen: false)
          .fetchQuestions(widget.quiz.id!);
    });
  }

  void _openAddQuestionSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddQuestionForm(quizId: widget.quiz.id!),
    );
  }

  @override
  Widget build(BuildContext context) {
    final quizProvider = Provider.of<QuizProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(widget.quiz.title)),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _statColumn('${quizProvider.questions.length}', 'Questions'),
                _statColumn('${widget.quiz.timePerQuestion}s', 'Per Question'),
                _statColumn(
                  '${quizProvider.questions.fold<int>(0, (sum, q) => sum + q.marks)}',
                  'Total Marks',
                ),
              ],
            ),
          ),
          Expanded(
            child: quizProvider.questions.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.help_outline, size: 70, color: AppColors.textGrey),
                  SizedBox(height: 12),
                  Text('এখনো কোনো প্রশ্ন যোগ হয়নি',
                      style: TextStyle(color: AppColors.textGrey)),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: quizProvider.questions.length,
              itemBuilder: (context, index) {
                final q = quizProvider.questions[index];
                return _buildQuestionCard(context, q, index + 1);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('প্রশ্ন যোগ করো', style: TextStyle(color: Colors.white)),
        onPressed: _openAddQuestionSheet,
      ),
    );
  }

  Widget _statColumn(String value, String label) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }

  Widget _buildQuestionCard(BuildContext context, QuestionModel q, int number) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: AppColors.primary,
                child: Text('$number',
                    style: const TextStyle(color: Colors.white, fontSize: 12)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  q.questionText,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                onPressed: () {
                  Provider.of<QuizProvider>(context, listen: false)
                      .deleteQuestion(q.id!, widget.quiz.id!);
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          _optionRow('A', q.optionA, q.correctAnswer == 'A'),
          _optionRow('B', q.optionB, q.correctAnswer == 'B'),
          _optionRow('C', q.optionC, q.correctAnswer == 'C'),
          _optionRow('D', q.optionD, q.correctAnswer == 'D'),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: Text('${q.marks} marks',
                style: const TextStyle(color: AppColors.textGrey, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _optionRow(String letter, String text, bool isCorrect) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          CircleAvatar(
            radius: 10,
            backgroundColor: isCorrect ? AppColors.success : AppColors.background,
            child: Text(
              letter,
              style: TextStyle(
                fontSize: 10,
                color: isCorrect ? Colors.white : AppColors.textGrey,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                color: isCorrect ? AppColors.success : AppColors.textDark,
                fontWeight: isCorrect ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
          if (isCorrect)
            const Icon(Icons.check_circle, size: 14, color: AppColors.success),
        ],
      ),
    );
  }
}

// ---------------- ADD QUESTION BOTTOM SHEET ----------------
class _AddQuestionForm extends StatefulWidget {
  final int quizId;
  const _AddQuestionForm({required this.quizId});

  @override
  State<_AddQuestionForm> createState() => _AddQuestionFormState();
}

class _AddQuestionFormState extends State<_AddQuestionForm> {
  final _questionController = TextEditingController();
  final _optionAController = TextEditingController();
  final _optionBController = TextEditingController();
  final _optionCController = TextEditingController();
  final _optionDController = TextEditingController();
  String _correctAnswer = 'A';
  int _marks = 1;
  bool _isSaving = false;

  Future<void> _submit() async {
    if (_questionController.text.trim().isEmpty ||
        _optionAController.text.trim().isEmpty ||
        _optionBController.text.trim().isEmpty ||
        _optionCController.text.trim().isEmpty ||
        _optionDController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('সব ফিল্ড পূরণ করো')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final question = QuestionModel(
      quizId: widget.quizId,
      questionText: _questionController.text.trim(),
      optionA: _optionAController.text.trim(),
      optionB: _optionBController.text.trim(),
      optionC: _optionCController.text.trim(),
      optionD: _optionDController.text.trim(),
      correctAnswer: _correctAnswer,
      marks: _marks,
    );

    await Provider.of<QuizProvider>(context, listen: false)
        .addQuestion(question);

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('নতুন প্রশ্ন যোগ করো',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _questionController,
                hintText: 'প্রশ্ন লেখো',
                icon: Icons.help_outline,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: _optionAController,
                hintText: 'Option A',
                icon: Icons.circle_outlined,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: _optionBController,
                hintText: 'Option B',
                icon: Icons.circle_outlined,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: _optionCController,
                hintText: 'Option C',
                icon: Icons.circle_outlined,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: _optionDController,
                hintText: 'Option D',
                icon: Icons.circle_outlined,
              ),
              const SizedBox(height: 16),
              const Text('সঠিক উত্তর', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: ['A', 'B', 'C', 'D'].map((letter) {
                  final isSelected = _correctAnswer == letter;
                  return ChoiceChip(
                    label: Text(letter),
                    selected: isSelected,
                    selectedColor: AppColors.success,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AppColors.textDark,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => setState(() => _correctAnswer = letter),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              const Text('Marks', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [1, 2, 5].map((m) {
                  final isSelected = _marks == m;
                  return ChoiceChip(
                    label: Text('$m'),
                    selected: isSelected,
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AppColors.textDark,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => setState(() => _marks = m),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              CustomButton(
                text: 'প্রশ্ন যোগ করো',
                isLoading: _isSaving,
                onPressed: _submit,
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}