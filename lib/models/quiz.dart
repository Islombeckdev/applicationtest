import "question.dart";

class Quiz {
  Quiz({required this.title, required this.questions});

  final String title;
  final List<Question> questions;

  Map<String, Object?> toMap() => {
        "title": title,
        "questions": questions.map((q) => q.toMap()).toList(),
      };

  static Quiz fromFirestore(Map<String, dynamic> map) {
    final raw = map["questions"] as List<dynamic>? ?? [];
    return Quiz(
      title: map["title"]?.toString() ?? "Quiz",
      questions: raw
          .map((e) => Question.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }
}
