class QuizModel {
  final int? id;
  final String title;
  final String subject;
  final int timePerQuestion; // seconds, default 10
  final int totalMarks;
  final String createdBy;

  QuizModel({
    this.id,
    required this.title,
    required this.subject,
    this.timePerQuestion = 10,
    required this.totalMarks,
    required this.createdBy,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'subject': subject,
      'timePerQuestion': timePerQuestion,
      'totalMarks': totalMarks,
      'createdBy': createdBy,
    };
  }

  factory QuizModel.fromMap(Map<String, dynamic> map) {
    return QuizModel(
      id: map['id'],
      title: map['title'],
      subject: map['subject'],
      timePerQuestion: map['timePerQuestion'],
      totalMarks: map['totalMarks'],
      createdBy: map['createdBy'],
    );
  }
}