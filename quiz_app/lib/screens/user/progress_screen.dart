import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/quiz_provider.dart';
import '../../utils/app_colors.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  List<Map<String, dynamic>> _results = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadResults();
  }

  Future<void> _loadResults() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final quizProvider = Provider.of<QuizProvider>(context, listen: false);
    final results = await quizProvider.getUserResults(auth.currentUser!.id!);
    setState(() {
      _results = results;
      _isLoading = false;
    });
  }

  double get _averagePercentage {
    if (_results.isEmpty) return 0;
    final total = _results.fold<double>(0, (sum, r) {
      final obtained = r['obtainedMarks'] as int;
      final total = r['totalMarks'] as int;
      return sum + (total == 0 ? 0 : (obtained / total) * 100);
    });
    return total / _results.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('আমার Progress')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _results.isEmpty
          ? const Center(
        child: Text(
          'এখনো কোনো Quiz সম্পন্ন করোনি',
          style: TextStyle(color: AppColors.textGrey),
        ),
      )
          : Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                const Text('গড় স্কোর', style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 6),
                Text(
                  '${_averagePercentage.toStringAsFixed(1)}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'মোট ${_results.length} টি Quiz সম্পন্ন হয়েছে',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _results.length,
              itemBuilder: (context, index) {
                final r = _results[index];
                final obtained = r['obtainedMarks'] as int;
                final total = r['totalMarks'] as int;
                final percent = total == 0 ? 0.0 : (obtained / total) * 100;
                final date = DateTime.parse(r['dateTaken']);

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.05), blurRadius: 8),
                    ],
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: percent >= 50
                            ? AppColors.success.withOpacity(0.15)
                            : AppColors.error.withOpacity(0.15),
                        child: Text(
                          '${percent.toStringAsFixed(0)}%',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: percent >= 50
                                ? AppColors.success
                                : AppColors.error,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              r['quizTitle'],
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              DateFormat('dd MMM yyyy, hh:mm a').format(date),
                              style: const TextStyle(
                                  fontSize: 11, color: AppColors.textGrey),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '$obtained/$total',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, color: AppColors.primary),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}