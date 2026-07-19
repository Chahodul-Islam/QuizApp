import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../utils/app_colors.dart';
import '../../widgets/custom_button.dart';
import 'user_home_screen.dart';

class ResultScreen extends StatelessWidget {
  final String quizTitle;
  final int obtainedMarks;
  final int totalMarks;
  final int totalQuestions;

  const ResultScreen({
    super.key,
    required this.quizTitle,
    required this.obtainedMarks,
    required this.totalMarks,
    required this.totalQuestions,
  });

  double get _percentage =>
      totalMarks == 0 ? 0 : (obtainedMarks / totalMarks) * 100;

  // ---------- ফলাফল অনুযায়ী মেসেজ, রঙ ও আইকন ঠিক করা ----------
  Map<String, dynamic> get _feedback {
    final p = _percentage;
    if (p >= 90) {
      return {
        'title': 'অসাধারণ! 🏆',
        'message':
        'তুমি একদম নিখুঁত পারফরম্যান্স দেখিয়েছো! তোমার প্রস্তুতি অত্যন্ত মজবুত। এভাবেই চালিয়ে যাও!',
        'color': AppColors.success,
        'icon': Icons.emoji_events_rounded,
      };
    } else if (p >= 75) {
      return {
        'title': 'দারুণ করেছো! 🎉',
        'message':
        'তুমি খুব ভালো ফলাফল করেছো! আরেকটু বেশি চর্চা করলে পরের বার একদম perfect score পাবে।',
        'color': AppColors.success,
        'icon': Icons.thumb_up_rounded,
      };
    } else if (p >= 50) {
      return {
        'title': 'ভালো চেষ্টা! 👍',
        'message':
        'তুমি গড় মানের ওপরে ফলাফল করেছো। যেসব প্রশ্ন ভুল হয়েছে সেগুলো আবার রিভিশন দাও, তাহলে দ্রুত উন্নতি করবে।',
        'color': AppColors.warning,
        'icon': Icons.trending_up_rounded,
      };
    } else if (p >= 30) {
      return {
        'title': 'আরও চেষ্টা দরকার 💪',
        'message':
        'চিন্তার কিছু নেই — এটা শেখার একটা ধাপ মাত্র। বিষয়টা আবার পড়ো এবং আরেকবার Quiz দাও, তুমি অবশ্যই ভালো করবে।',
        'color': AppColors.warning,
        'icon': Icons.menu_book_rounded,
      };
    } else {
      return {
        'title': 'হাল ছেড়ো না! 🌱',
        'message':
        'প্রত্যেকের শুরুটা কঠিন হয়। বিষয়টা ভালোভাবে পড়ে আবার চেষ্টা করো — অনুশীলনই সাফল্যের চাবিকাঠি। তুমি পারবে!',
        'color': AppColors.error,
        'icon': Icons.favorite_rounded,
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    final feedback = _feedback;
    final Color themeColor = feedback['color'];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Text(
                quizTitle,
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.textGrey,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 20),

              // ---------- CIRCULAR PROGRESS SCORE ----------
              CircularPercentIndicator(
                radius: 100,
                lineWidth: 16,
                percent: (_percentage / 100).clamp(0.0, 1.0),
                animation: true,
                animationDuration: 1200,
                circularStrokeCap: CircularStrokeCap.round,
                backgroundColor: AppColors.background,
                progressColor: themeColor,
                center: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${_percentage.toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: themeColor,
                      ),
                    ),
                    Text(
                      '$obtainedMarks / $totalMarks marks',
                      style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // ---------- FEEDBACK CARD ----------
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Icon(feedback['icon'], size: 42, color: themeColor),
                    const SizedBox(height: 12),
                    Text(
                      feedback['title'],
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      feedback['message'],
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: AppColors.textGrey,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ---------- STATS ROW ----------
              Row(
                children: [
                  Expanded(
                    child: _statCard(
                      'প্রশ্ন সংখ্যা',
                      '$totalQuestions',
                      Icons.help_outline,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statCard(
                      'প্রাপ্ত নম্বর',
                      '$obtainedMarks',
                      Icons.star_outline,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),

              CustomButton(
                text: 'হোম এ ফিরে যাও',
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const UserHomeScreen()),
                        (route) => false,
                  );
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: 22),
          const SizedBox(height: 6),
          Text(value,
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
        ],
      ),
    );
  }
}