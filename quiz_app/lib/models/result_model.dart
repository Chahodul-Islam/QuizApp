class ResultModel {
  final int? id;
  final int userId;
  final int quizId;
  final String quizTitle;
  final int obtainedMarks;
  final int totalMarks;
  final String dateTaken;

  ResultModel({
    this.id,
    required this.userId,
    required this.quizId,
    required this.quizTitle,
    required this.obtainedMarks,
    required this.totalMarks,
    required this.dateTaken,
  });

  double get percentage => (obtainedMarks / totalMarks) * 100;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'quizId': quizId,
      'quizTitle': quizTitle,
      'obtainedMarks': obtainedMarks,
      'totalMarks': totalMarks,
      'dateTaken': dateTaken,
    };
  }

  factory ResultModel.fromMap(Map<String, dynamic> map) {
    return ResultModel(
      id: map['id'],
      userId: map['userId'],
      quizId: map['quizId'],
      quizTitle: map['quizTitle'],
      obtainedMarks: map['obtainedMarks'],
      totalMarks: map['totalMarks'],
      dateTaken: map['dateTaken'],
    );
  }
}